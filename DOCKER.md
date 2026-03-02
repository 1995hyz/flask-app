# Flask Application - Docker Guide

## Overview
A simple Flask web application containerized using Docker on Amazon Linux 2023.

## Application Information
- **Port**: 5000
- **Framework**: Flask 3.0.0
- **Python Version**: 3.9
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023

## Routes
- `/` - Home page with HTML template
- `/about` - Simple about page  
- `/api/hello` - JSON API endpoint

## Building the Docker Image
```bash
docker build -t flask-app .
```

## Running the Container
```bash
# Run with default settings
docker run -p 5000:5000 flask-app

# Run in background (detached mode)
docker run -d -p 5000:5000 flask-app

# Run with custom port mapping
docker run -p 8080:5000 flask-app
```

## Environment Variables
The following environment variables can be configured (optional):

- `FLASK_HOST` - Host address for Flask to bind to (default: 0.0.0.0)
- `FLASK_PORT` - Port number for Flask to listen on (default: 5000)  
- `FLASK_DEBUG` - Enable Flask debug mode for development (default: True)

### Running with Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Health Check
Once running, verify the application is working:
```bash
# Check if container is running
curl http://localhost:5000

# Test API endpoint
curl http://localhost:5000/api/hello
```

## Security Considerations
- The container runs with a non-root user (`appuser`) for enhanced security
- For production deployments, consider using a production WSGI server like Gunicorn instead of Flask's development server
- **Secret Handling**: For production environments, use [AWS ECS with Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) or [AWS EKS with Secrets Manager/KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) to handle sensitive environment variables securely

## Production Considerations
- The current configuration uses Flask's development server with debug mode enabled
- For production deployment, recommend using a production WSGI server like Gunicorn
- Consider implementing proper logging configuration for containerized environments
- Set `FLASK_DEBUG=False` in production environments

## Troubleshooting
- If the container fails to start, check logs with: `docker logs <container_id>`
- Ensure port 5000 is not already in use on the host system
- Verify all dependencies are properly installed by checking the build logs