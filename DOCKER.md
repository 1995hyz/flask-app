# Flask Application - Docker Instructions

## Overview
This document provides instructions for running the containerized Flask application.

## Docker Image
- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Application**: Flask web application with HTML templating and JSON API endpoints
- **Port**: 5000 (exposed)
- **User**: Runs as non-root user `appuser` for security

## Build the Docker Image
```bash
docker build -t flask-app .
```

## Run the Container

### Basic Run (with defaults)
```bash
docker run -p 5000:5000 flask-app
```

### Run with Custom Configuration
```bash
docker run \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Environment Variables

| Variable | Description | Required | Default Value |
|----------|-------------|----------|---------------|
| `FLASK_HOST` | Host address for Flask to bind to | No | `0.0.0.0` |
| `FLASK_PORT` | Port number for the Flask server | No | `5000` |
| `FLASK_DEBUG` | Enable debug mode (`true`/`false`) | No | `false` |

## Application Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Home page with HTML interface |
| `/about` | GET | Simple about page |
| `/api/hello` | GET | JSON API endpoint |

## Security Considerations

### Secret Management
- **ECS Deployments**: Use [AWS ECS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive environment variables
- **EKS Deployments**: Use [AWS EKS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secret management

### Container Security
- Application runs as non-root user (`appuser`)
- Only necessary Python packages installed
- Minimal attack surface with Amazon Linux base image

## Health Check
The application serves HTTP traffic on the configured port. Health checks can be performed using:
```bash
curl http://localhost:5000/api/hello
```
Expected response: `{"message": "Hello from Flask API!"}`

## Troubleshooting

### Container Won't Start
1. Check port conflicts: Ensure the host port is not already in use
2. Verify environment variables: Check that `FLASK_PORT` matches the exposed port mapping
3. Check logs: `docker logs <container_id>`

### Application Not Accessible
1. Verify port mapping: `-p <host_port>:<container_port>`
2. Check firewall settings on host machine
3. Ensure `FLASK_HOST` is set to `0.0.0.0` (default)

### Debug Mode in Production
- Always set `FLASK_DEBUG=false` in production environments
- Debug mode should only be used in development

## Production Deployment
- Use container orchestration (ECS, EKS, or similar)
- Configure appropriate resource limits (CPU, memory)
- Set up load balancing for multiple instances
- Implement proper monitoring and logging
- Use environment-specific configuration management