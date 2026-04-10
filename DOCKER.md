# Docker Deployment Guide

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Application Details
- **Application Type:** Flask Web Application
- **Language:** Python 3.9
- **Framework:** Flask 3.0.0
- **Port:** 5000
- **Base Image:** Amazon Linux 2023

## Prerequisites
- Docker installed and running
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root:

```bash
docker build -t flask-app:latest .
```

The build process will:
1. Pull the Amazon Linux 2023 base image
2. Install Python 3.9 and pip
3. Create a non-root user (appuser)
4. Install application dependencies from requirements.txt
5. Copy application code
6. Configure the container to run as non-root user

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=False \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  --name flask-app \
  flask-app:latest
```

### Run with Custom Port Mapping

```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

This maps host port 8080 to container port 5000.

## Environment Variables

The application supports the following environment variables:

| Variable | Description | Required | Default | Example |
|----------|-------------|----------|---------|---------|
| `FLASK_DEBUG` | Enable/disable Flask debug mode | No | `False` | `False`, `True` |
| `FLASK_HOST` | Host address to bind to | No | `0.0.0.0` | `0.0.0.0`, `127.0.0.1` |
| `FLASK_PORT` | Port number for the application | No | `5000` | `5000`, `8080` |

### Environment Variable Notes
- **FLASK_DEBUG**: Should always be `False` in production environments for security
- **FLASK_HOST**: Use `0.0.0.0` to allow external connections (required for containers)
- **FLASK_PORT**: Must match the port exposed in the Dockerfile (5000)

## Secret Management

This application does not require any secrets or credentials. If you need to add sensitive configuration in the future:

### For Amazon ECS Deployments
Use AWS Secrets Manager or Systems Manager Parameter Store:
- [ECS Secrets Management Documentation](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)

### For Amazon EKS Deployments
Use Kubernetes Secrets with AWS Secrets Manager integration:
- [EKS Secrets Management Documentation](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

## Accessing the Application

Once the container is running, access the application at:

- **Home Page:** http://localhost:5000/
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

If you mapped to a different port (e.g., 8080), use that port instead.

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### View Real-time Logs
```bash
docker logs -f flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Start the Container
```bash
docker start flask-app
```

### Remove the Container
```bash
docker rm -f flask-app
```

### Execute Commands in Running Container
```bash
docker exec -it flask-app /bin/bash
```

## Health Checks

The application responds to HTTP requests on port 5000. You can implement health checks:

### Docker Health Check (add to Dockerfile)
```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/ || exit 1
```

### Manual Health Check
```bash
curl http://localhost:5000/
```

Expected response: HTML page with "Welcome to Flask!"

## Troubleshooting

### Container Won't Start
1. Check logs: `docker logs flask-app`
2. Verify port 5000 is not already in use: `netstat -an | grep 5000`
3. Ensure Docker has sufficient resources

### Cannot Access Application
1. Verify container is running: `docker ps`
2. Check port mapping: `docker port flask-app`
3. Ensure firewall allows connections to the mapped port
4. Verify FLASK_HOST is set to `0.0.0.0` (not `127.0.0.1`)

### Permission Errors
The application runs as non-root user `appuser`. If you need to modify files:
```bash
docker exec -u root -it flask-app /bin/bash
```

## Production Considerations

### Use a Production WSGI Server
The Flask development server is not suitable for production. Consider using:

**Gunicorn (Recommended):**
1. Add to requirements.txt: `gunicorn==21.2.0`
2. Update CMD in Dockerfile: `CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]`

**uWSGI:**
1. Add to requirements.txt: `uwsgi==2.0.23`
2. Update CMD in Dockerfile: `CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4"]`

### Resource Limits
When deploying to ECS or EKS, set appropriate resource limits:
- **Memory:** 256-512 MB (minimum)
- **CPU:** 0.25-0.5 vCPU (minimum)

### Logging
Application logs are sent to stdout/stderr and will be automatically captured by:
- **ECS:** CloudWatch Logs
- **EKS:** Container runtime logs (accessible via kubectl logs)

## Deployment to AWS

### Amazon ECS
1. Push image to Amazon ECR
2. Create ECS task definition with the image
3. Configure environment variables in task definition
4. Deploy as ECS service

### Amazon EKS
1. Push image to Amazon ECR
2. Create Kubernetes deployment manifest
3. Configure environment variables in deployment
4. Apply manifest: `kubectl apply -f deployment.yaml`

## Image Information

- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9.25
- **User:** appuser (non-root)
- **Working Directory:** /app
- **Exposed Port:** 5000

## Dependencies

The application requires the following Python packages (installed automatically during build):
- Flask 3.0.0
- Werkzeug 3.0.1
- Jinja2 3.1.6
- itsdangerous 2.2.0
- blinker 1.9.0
- click 8.1.8

## Security Notes

- ✅ Container runs as non-root user (appuser)
- ✅ No hardcoded secrets in the codebase
- ✅ Debug mode disabled by default
- ✅ Minimal base image (Amazon Linux 2023)
- ✅ Only necessary dependencies installed

## Support

For issues or questions:
1. Check application logs: `docker logs flask-app`
2. Review this documentation
3. Verify environment variables are set correctly
4. Ensure all prerequisites are met
