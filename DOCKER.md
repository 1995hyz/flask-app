# Flask Application - Docker Instructions

This document provides instructions for running the containerized Flask application.

## Application Overview

A simple Flask web application with HTML templates and API endpoints.

**Features:**
- Web interface with HTML template rendering  
- RESTful API endpoint (`/api/hello`)
- Static content serving
- Production-ready configuration via environment variables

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

## Environment Variables

The application supports the following environment variables for configuration:

| Variable | Description | Default | Required |
|----------|-------------|---------|-----------|
| `FLASK_HOST` | Host interface for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to bind to | `5000` | No |
| `FLASK_DEBUG` | Enable/disable Flask debug mode for development | `false` | No |

## Application Endpoints

- **GET /** - Home page with HTML template
- **GET /about** - Simple about page  
- **GET /api/hello** - JSON API endpoint

## Access the Application

After starting the container, access the application at:
- **Local**: http://localhost:5000
- **Container Network**: http://container-ip:5000

## Security Considerations

### Secret Management
For production deployments with sensitive configuration:

- **AWS ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for secure secret handling
- **AWS EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secure secret management

### Production Deployment Notes
- The application runs with a non-root user (`appuser`) for security
- Debug mode is disabled by default in containerized environments
- For production workloads, consider using a production WSGI server like Gunicorn

## Troubleshooting

### Common Issues
1. **Port conflicts**: Ensure port 5000 is available or change the mapping
2. **Permission errors**: The container runs as non-root user `appuser`
3. **Network access**: Verify firewall rules allow traffic on the specified port

### Container Logs
```bash
docker logs <container-id>
```

## Build Information

- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version**: 3.9
- **Flask Version**: 3.0.0
- **Application Port**: 5000
- **User**: appuser (non-root)