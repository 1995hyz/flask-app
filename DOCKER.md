# Docker Deployment Guide

## Flask Application Container

This guide explains how to build, run, and deploy the containerized Flask application.

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

The application will be available at `http://localhost:5000`

## Environment Variables

The following environment variables can be configured when running the container:

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_HOST` | Host interface for Flask application to bind to | No | 0.0.0.0 |
| `FLASK_PORT` | Port number for Flask application to listen on | No | 5000 |
| `FLASK_DEBUG` | Enable/disable Flask debug mode for development | No | False |

### Example with Environment Variables
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app
```

## Container Details

- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version**: 3.9
- **Application Port**: 5000 (default)
- **User**: appuser (non-root for security)
- **Working Directory**: /app

## Application Routes

- `/` - Home page with HTML template
- `/about` - Simple about page  
- `/api/hello` - JSON API endpoint

## Security Features

- ✅ Runs as non-root user (appuser)
- ✅ Minimal attack surface with Amazon Linux base
- ✅ Production environment settings
- ✅ No sensitive information in container image

## Production Deployment

### AWS ECS Deployment

For production deployment on AWS ECS, consider:

1. **Environment Variables**: Use ECS task definitions to inject environment variables
2. **Secrets Management**: Use [AWS Secrets Manager with ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive configuration
3. **Health Checks**: Configure ECS health checks on the `/` endpoint
4. **Load Balancer**: Use Application Load Balancer for high availability
5. **Logging**: ECS will automatically capture stdout/stderr logs

### AWS EKS Deployment

For Kubernetes deployment on AWS EKS:

1. **Secrets**: Use [Kubernetes Secrets with AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)
2. **ConfigMaps**: Use ConfigMaps for non-sensitive configuration
3. **Health Checks**: Configure liveness and readiness probes
4. **Service**: Use Kubernetes Services for load balancing
5. **Ingress**: Use AWS Load Balancer Controller for ingress

## Troubleshooting

### Container Won't Start
- Check logs: `docker logs flask-app`
- Verify port conflicts: `docker ps` and `netstat -tulpn`

### Application Not Accessible
- Confirm port mapping: `docker port flask-app`
- Check firewall rules and security groups (in cloud environments)

### Permission Issues
- Container runs as `appuser` (non-root) for security
- File permissions are set correctly during build

## Development

### Local Development with Docker
```bash
# Build and run with debug mode
docker run -it \
  -p 5000:5000 \
  -e FLASK_DEBUG=true \
  --name flask-app-dev \
  flask-app
```

### Volume Mounting for Development
```bash
# Mount source code for live development
docker run -it \
  -p 5000:5000 \
  -v $(pwd):/app \
  -e FLASK_DEBUG=true \
  --name flask-app-dev \
  flask-app
```

## Build Optimization

The Dockerfile includes several optimizations:
- Multi-layer caching with requirements.txt copied first
- `.dockerignore` file to reduce build context
- Non-root user for security
- Production environment variables
- Minimal base image with only required dependencies