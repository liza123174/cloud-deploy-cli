#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$PWD"

echo "======================================"
echo " CloudDeploy EC2 Provisioning"
echo "======================================"
echo ""

# --------------------------------------
# Check AWS CLI
# --------------------------------------

if ! command -v aws >/dev/null 2>&1; then
    echo "❌ AWS CLI is not installed."
    exit 1
fi

echo "Checking AWS credentials..."

if ! aws sts get-caller-identity >/dev/null 2>&1; then
    echo "❌ AWS credentials are not configured."
    echo ""
    echo "Run:"
    echo "aws configure"
    exit 1
fi

echo "✅ AWS credentials verified."
echo ""

# --------------------------------------
# Configuration
# --------------------------------------

read -p "AWS Region [ap-south-1]: " AWS_REGION
AWS_REGION=${AWS_REGION:-ap-south-1}

read -p "EC2 Instance Type [t3.micro]: " INSTANCE_TYPE
INSTANCE_TYPE=${INSTANCE_TYPE:-t3.micro}

echo ""

# --------------------------------------
# Project name
# --------------------------------------

PROJECT_NAME=$(basename "$PROJECT_DIR" \
    | tr '[:upper:]' '[:lower:]' \
    | tr ' ' '-')

KEY_NAME="clouddeploy-${PROJECT_NAME}"
SG_NAME="clouddeploy-${PROJECT_NAME}-sg"

echo "Project      : $PROJECT_NAME"
echo "Region       : $AWS_REGION"
echo "Instance     : $INSTANCE_TYPE"
echo "Key Pair     : $KEY_NAME"
echo ""

# --------------------------------------
# Create CloudDeploy directory
# --------------------------------------

CLOUDDEPLOY_DIR="$PROJECT_DIR/.clouddeploy"

mkdir -p "$CLOUDDEPLOY_DIR"

# Ensure CloudDeploy can write deployment files
if [ ! -w "$CLOUDDEPLOY_DIR" ]; then
    echo "Fixing CloudDeploy directory permissions..."
    sudo chown -R "$(whoami):$(id -gn)" "$CLOUDDEPLOY_DIR"
fi

# --------------------------------------
# Create Key Pair
# --------------------------------------

KEY_FILE="$CLOUDDEPLOY_DIR/${KEY_NAME}.pem"

echo "Checking EC2 key pair..."

KEY_EXISTS=$(aws ec2 describe-key-pairs \
    --region "$AWS_REGION" \
    --key-names "$KEY_NAME" \
    --query 'KeyPairs[0].KeyName' \
    --output text 2>/dev/null)

if [ "$KEY_EXISTS" = "$KEY_NAME" ]; then

    echo "✅ Key pair already exists."

    if [ ! -f "$KEY_FILE" ]; then
        echo "❌ Private key is missing:"
        echo "$KEY_FILE"
        echo ""
        echo "CloudDeploy cannot recover an existing AWS private key."
        echo "Delete the AWS key pair and run provision again."
        exit 1
    fi

else

    echo "Creating new key pair..."

    # Remove stale local private key if it exists
    if [ -f "$KEY_FILE" ]; then
        rm -f "$KEY_FILE"
    fi

    aws ec2 create-key-pair \
        --region "$AWS_REGION" \
        --key-name "$KEY_NAME" \
        --query 'KeyMaterial' \
        --output text > "$KEY_FILE"

    if [ $? -ne 0 ]; then
        echo "❌ Failed to create key pair."
        exit 1
    fi

    chmod 400 "$KEY_FILE"

    echo "✅ Key pair created."
    echo "Private key: $KEY_FILE"

fi

echo ""

# --------------------------------------
# Find Default VPC
# --------------------------------------

echo "Finding default VPC..."

VPC_ID=$(aws ec2 describe-vpcs \
    --region "$AWS_REGION" \
    --filters "Name=isDefault,Values=true" \
    --query 'Vpcs[0].VpcId' \
    --output text)

if [ -z "$VPC_ID" ] || [ "$VPC_ID" = "None" ]; then
    echo "❌ Default VPC not found."
    exit 1
fi

echo "✅ VPC: $VPC_ID"
echo ""

# --------------------------------------
# Find Subnet
# --------------------------------------

SUBNET_ID=$(aws ec2 describe-subnets \
    --region "$AWS_REGION" \
    --filters \
    "Name=vpc-id,Values=$VPC_ID" \
    "Name=default-for-az,Values=true" \
    --query 'Subnets[0].SubnetId' \
    --output text)

if [ -z "$SUBNET_ID" ] || [ "$SUBNET_ID" = "None" ]; then
    echo "❌ Default subnet not found."
    exit 1
fi

echo "✅ Subnet: $SUBNET_ID"
echo ""

# --------------------------------------
# Detect public IP
# --------------------------------------

echo "Detecting your public IP..."

MY_IP=$(curl -s --max-time 5 https://checkip.amazonaws.com)

if [ -z "$MY_IP" ]; then
    echo "⚠️ Could not detect public IP."
    echo "Using SSH access from anywhere."
    SSH_CIDR="0.0.0.0/0"
else
    SSH_CIDR="${MY_IP}/32"
    echo "✅ Your public IP: $MY_IP"
fi

echo ""

# --------------------------------------
# Security Group
# --------------------------------------

echo "Checking Security Group..."

SG_ID=$(aws ec2 describe-security-groups \
    --region "$AWS_REGION" \
    --filters \
    "Name=group-name,Values=$SG_NAME" \
    "Name=vpc-id,Values=$VPC_ID" \
    --query 'SecurityGroups[0].GroupId' \
    --output text 2>/dev/null)

if [ -z "$SG_ID" ] || [ "$SG_ID" = "None" ]; then

    echo "Creating Security Group..."

    SG_ID=$(aws ec2 create-security-group \
        --region "$AWS_REGION" \
        --group-name "$SG_NAME" \
        --description "CloudDeploy Security Group" \
        --vpc-id "$VPC_ID" \
        --query 'GroupId' \
        --output text)

    if [ $? -ne 0 ]; then
        echo "❌ Failed to create Security Group."
        exit 1
    fi

    echo "✅ Security Group created: $SG_ID"

else

    echo "✅ Using existing Security Group: $SG_ID"

fi

echo ""

# --------------------------------------
# Security Rules
# --------------------------------------

echo "Configuring HTTP access..."

aws ec2 authorize-security-group-ingress \
    --region "$AWS_REGION" \
    --group-id "$SG_ID" \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0 >/dev/null 2>&1 || true

echo "✅ HTTP : 80"

echo "Configuring SSH access..."

aws ec2 authorize-security-group-ingress \
    --region "$AWS_REGION" \
    --group-id "$SG_ID" \
    --protocol tcp \
    --port 22 \
    --cidr "$SSH_CIDR" >/dev/null 2>&1 || true

echo "✅ SSH : 22 → $SSH_CIDR"

echo ""

# --------------------------------------
# Find Ubuntu AMI
# --------------------------------------

# --------------------------------------
# Find Ubuntu AMI
# --------------------------------------

echo "Finding Ubuntu 24.04 AMI..."

AMI_ID=$(aws ssm get-parameter \
    --region "$AWS_REGION" \
    --name "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id" \
    --query 'Parameter.Value' \
    --output text)

if [ -z "$AMI_ID" ] || [ "$AMI_ID" = "None" ]; then
    echo "❌ Ubuntu AMI not found."
    exit 1
fi

echo "✅ Ubuntu AMI: $AMI_ID"
echo ""
# --------------------------------------
# Launch EC2
# --------------------------------------

echo "Launching EC2 instance..."

INSTANCE_ID=$(aws ec2 run-instances \
    --region "$AWS_REGION" \
    --image-id "$AMI_ID" \
    --instance-type "$INSTANCE_TYPE" \
    --key-name "$KEY_NAME" \
    --security-group-ids "$SG_ID" \
    --subnet-id "$SUBNET_ID" \
    --tag-specifications \
    "ResourceType=instance,Tags=[{Key=Name,Value=CloudDeploy-$PROJECT_NAME}]" \
    --query 'Instances[0].InstanceId' \
    --output text)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "❌ Failed to launch EC2."
    exit 1
fi

echo "✅ EC2 created: $INSTANCE_ID"
echo ""

# --------------------------------------
# Wait for instance
# --------------------------------------

echo "Waiting for EC2 to become running..."

aws ec2 wait instance-running \
    --region "$AWS_REGION" \
    --instance-ids "$INSTANCE_ID"

if [ $? -ne 0 ]; then
    echo "❌ Failed while waiting for EC2."
    exit 1
fi

echo "✅ EC2 is running."
echo ""

# --------------------------------------
# Get Public IP
# --------------------------------------

PUBLIC_IP=$(aws ec2 describe-instances \
    --region "$AWS_REGION" \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

if [ -z "$PUBLIC_IP" ] || [ "$PUBLIC_IP" = "None" ]; then
    echo "❌ Public IP not available."
    exit 1
fi

# --------------------------------------
# Save State
# --------------------------------------

STATE_FILE="$PROJECT_DIR/.clouddeploy-state"

cat > "$STATE_FILE" <<EOF
AWS_REGION="$AWS_REGION"
INSTANCE_ID="$INSTANCE_ID"
PUBLIC_IP="$PUBLIC_IP"
KEY_NAME="$KEY_NAME"
KEY_FILE="$KEY_FILE"
SG_ID="$SG_ID"
PROJECT_NAME="$PROJECT_NAME"
EOF

chmod 600 "$STATE_FILE"

echo "======================================"
echo " EC2 Provisioning Completed"
echo "======================================"
echo ""
echo "Project      : $PROJECT_NAME"
echo "Instance ID  : $INSTANCE_ID"
echo "Public IP    : $PUBLIC_IP"
echo "Region       : $AWS_REGION"
echo "Key Pair     : $KEY_NAME"
echo "Private Key  : $KEY_FILE"
echo ""
echo "✅ Infrastructure state saved."
echo ""
echo "Infrastructure ready."
echo ""