# Flask Application Docker Guide

## Overview
This guide contains instructions for running the containerized Flask web application.

## Application Details
- **Application Type**: Python Flask web application
- **Port**: 5000 (configurable via PORT environment variable)
- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9

## Available Routes
- `/` - Home page with HTML template
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint

## Build Instructions

### Prerequisites
- Docker installed and running

### Building the Image
```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command
```bash
docker run -p 5000:5000 flask-app
```

### With Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_ENV=development \
  -e PORT=5000 \
  -e HOST=0.0.0.0 \
  flask-app
```

## Environment Variables

### Optional Environment Variables
| Variable | Description | Default Value |
|----------|-------------|---------------|
| `FLASK_ENV` | Flask environment mode (development/production) | `production` |
| `PORT` | Port number for the Flask application to listen on | `5000` |
| `HOST` | Host address to bind the Flask application to | `0.0.0.0` |

**Note**: No environment variables are required for basic operation. The application will use default values if not provided.

## Container Security Features
- Runs as non-root user (`appuser`)
- Minimal base image (Amazon Linux 2023)
- Production dependencies only
- No debug mode in production (when FLASK_ENV=production)

## Accessing the Application
After starting the container, access the application at:
- Web Interface: `http://localhost:5000`
- API Endpoint: `http://localhost:5000/api/hello`
- About Page: `http://localhost:5000/about`

## Production Deployment Considerations

### Container Orchestration
This container is ready for deployment in:
- Amazon ECS (Elastic Container Service)
- Amazon EKS (Elastic Kubernetes Service)
- Docker Compose
- Other container orchestration platforms

### Secrets Management
For production deployments with sensitive configuration:

- **ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely pass secrets as environment variables
- **EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or Kubernetes native secrets with KMS encryption

### Logging
- Application logs are sent to stdout/stderr (container-friendly)
- No persistent storage required
- Compatible with AWS CloudWatch Logs

### Health Check
The application responds to HTTP requests on the root path (`/`) which can be used for health checks:
```bash
curl http://localhost:5000/
```

## Troubleshooting

### Container Won't Start
1. Check if port 5000 is available on the host
2. Verify Docker is running
3. Check container logs: `docker logs <container-id>`

### Application Not Responding
1. Ensure the container is running: `docker ps`
2. Verify port mapping: `-p 5000:5000`
3. Check if firewall is blocking the port

### Debug Mode Issues
- In production, set `FLASK_ENV=production` to disable debug mode
- Debug mode is enabled when `FLASK_ENV=development`