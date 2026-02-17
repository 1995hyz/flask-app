# Docker Setup for Flask Application

## Overview
This Flask application has been containerized using Docker with Amazon Linux 2023 as the base image.

## Building the Docker Image

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run
```bash
docker run -p 5000:5000 flask-app
```

### Run with Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  flask-app
```

## Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_DEBUG` | Enable/disable Flask debug mode | `false` | No |
| `FLASK_HOST` | Host IP address for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to listen on | `5000` | No |

## Container Details

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Exposed Port**: 5000
- **User**: `appuser` (non-root for security)
- **Working Directory**: `/app`

## Application Endpoints

Once running, the application provides:

- `http://localhost:5000/` - Home page with HTML template
- `http://localhost:5000/about` - Simple about page  
- `http://localhost:5000/api/hello` - JSON API endpoint

## Security Considerations

### Secret Management
For production deployments, use:
- [ECS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive environment variables in ECS
- [EKS Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) for Kubernetes deployments

### Container Security
- Application runs as non-root user (`appuser`)
- Minimal attack surface with Amazon Linux 2023
- Only required dependencies installed
- Build cache optimized with proper layer ordering

## Development vs Production

### Development
```bash
docker run -p 5000:5000 -e FLASK_DEBUG=true flask-app
```

### Production  
```bash
docker run -p 5000:5000 -e FLASK_DEBUG=false flask-app
```

## Troubleshooting

### Container Logs
```bash
docker logs <container-id>
```

### Interactive Shell
```bash
docker run -it --entrypoint /bin/bash flask-app
```

### Port Issues
Ensure port 5000 is not already in use:
```bash
lsof -i :5000
```