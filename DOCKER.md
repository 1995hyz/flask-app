# Docker Configuration for Flask Application

This document provides instructions for running the containerized Flask application.

## Overview
This Flask web application has been containerized using Docker and is ready for deployment on AWS ECS or EKS.

## Docker Image Details
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Runtime**: Python 3.9
- **Application Port**: 5000
- **User**: Non-root user (appuser) for security

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -p 5000:5000 flask-app
```

The application will be accessible at: http://localhost:5000

## Available Endpoints
- `/` - Home page with HTML template and API test functionality
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint returning a greeting message

## Environment Variables

The application supports the following optional environment variables for configuration:

- `FLASK_HOST` - Host interface for Flask to bind to (default: 0.0.0.0)
- `FLASK_PORT` - Port number for Flask to listen on (default: 5000)  
- `FLASK_DEBUG` - Enable/disable Flask debug mode (default: enabled in current setup)

### Example with Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Production Deployment Considerations

### Security
- The container runs as a non-root user (`appuser`) for enhanced security
- No sensitive data or credentials are embedded in the image

### Secrets Management
For production deployments with sensitive configuration:
- **AWS ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **AWS EKS**: Use [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) for secure secret handling

### Resource Requirements
- **Memory**: Minimum 128MB, recommended 256MB
- **CPU**: 0.25 vCPU should be sufficient for light workloads
- **Storage**: Ephemeral storage, no persistent volumes required

### Health Check
For container orchestration platforms, you can use the following health check:
```bash
curl -f http://localhost:5000/api/hello || exit 1
```

### Production WSGI Server
The current setup uses Flask's development server. For production deployments, consider:
1. Using a production WSGI server like Gunicorn
2. Adding reverse proxy (nginx) if needed
3. Implementing proper logging configuration

## Container Registry
The built Docker image has been successfully tested and is ready for upload to AWS ECR or other container registries.

## Troubleshooting
- If the container fails to start, check that port 5000 is not already in use
- Verify all required files (app.py, requirements.txt, templates/) are present
- Check container logs: `docker logs <container-id>`

## Files Included
- `Dockerfile` - Container build configuration  
- `.dockerignore` - Build context optimization
- `app.py` - Main Flask application
- `requirements.txt` - Python dependencies
- `templates/index.html` - HTML template