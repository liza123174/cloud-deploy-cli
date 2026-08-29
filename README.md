# CloudDeploy CLI

CloudDeploy CLI is a Bash-based deployment automation tool that simplifies containerized application deployment.

## Features

- Automatic project detection
- Dockerfile generation
- .dockerignore generation
- clouddeploy.yml generation
- Docker image build
- Docker image tagging
- Docker Hub push
- EC2 remote deployment
- Deployment status check

## Commands

```bash
clouddeploy init
```

Initialize a project.

```bash
clouddeploy deploy
```

Build, push and deploy.

```bash
clouddeploy status
```

Check deployment readiness.

## Supported Frameworks

| Framework | Status |
|-----------|--------|
| Flask | ✅ |
| Python | ✅ |
| Django | 🚧 |
| Node.js | 🚧 |
| React | 🚧 |
| Next.js | 🚧 |

## Future Roadmap

- Kubernetes
- AWS ECS
- Rollback
- Deployment Logs
- Multi-cloud support