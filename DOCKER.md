# Flask Application - Docker Container

This document provides instructions for running the Flask application in a Docker container.

## Overview

A simple Flask web application with HTML templates and JSON API endpoints, containerized for easy deployment.

## Application Details

- **Port**: 5000
- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9
- **Framework**: Flask 3.0.0

## Routes

- `/` - Home page with HTML template
- `/about` - Simple about page  
- `/api/hello` - JSON API endpoint

## Building the Docker Image

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Usage
```bash
docker run -p 5000:5000 flask-app
```

### With Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=false \
  flask-app
```

### Background Mode
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_HOST` | Host address for Flask application binding | No | 0.0.0.0 |
| `FLASK_PORT` | Port number for Flask application | No | 5000 |
| `FLASK_DEBUG` | Debug mode flag for Flask application | No | true |

**⚠️ Production Note**: Set `FLASK_DEBUG=false` in production environments.

## Accessing the Application

Once running, access the application at:
- http://localhost:5000

## Health Check

Test the API endpoint:
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Deployment

### ECS (Amazon Elastic Container Service)
- Use task definitions to manage environment variables
- Leverage [AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive configuration
- Set `FLASK_DEBUG=false` for production

### EKS (Amazon Elastic Kubernetes Service)
- Use ConfigMaps for environment variables
- Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or native Kubernetes Secrets for sensitive data
- Consider using a production WSGI server like Gunicorn instead of the development server

## Security Recommendations

- **Environment Variables**: Avoid hardcoding sensitive values. Use AWS Secrets Manager or environment variables for configuration.
- **Production WSGI Server**: Replace Flask's development server with a production-ready server like Gunicorn for production deployments.
- **Debug Mode**: Always disable debug mode (`FLASK_DEBUG=false`) in production environments.

## Container Information

- **User**: Runs as non-root user `appuser`
- **Working Directory**: `/app`
- **Exposed Port**: 5000
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023