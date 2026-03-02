# Flask Application - Docker Configuration

This document provides instructions for building and running the Flask application in a Docker container.

## Quick Start

### Build the Docker image
```bash
docker build -t flask-app .
```

### Run the container
```bash
docker run -p 5000:5000 flask-app
```

The application will be available at: http://localhost:5000

## Environment Variables

The Flask application supports the following environment variables for configuration:

| Variable | Description | Required | Default Value |
|----------|-------------|----------|---------------|
| `FLASK_HOST` | Host address to bind the Flask application | No | `0.0.0.0` |
| `FLASK_PORT` | Port number for the Flask application | No | `5000` |
| `FLASK_DEBUG` | Enable Flask debug mode (true/false) | No | `false` |

### Running with Environment Variables

```bash
# Example: Run on port 8080 with debug mode enabled
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=true \
  flask-app
```

## Application Routes

The Flask application provides the following endpoints:

- `/` - Home page with HTML template and API test functionality
- `/about` - Simple about page  
- `/api/hello` - JSON API endpoint that returns a greeting message

## Container Details

- **Base Image:** `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version:** 3.9
- **Application User:** `appuser` (non-root)
- **Working Directory:** `/app`
- **Exposed Port:** 5000

## Security Features

- Runs as non-root user (`appuser`)
- Minimal base image with only required packages
- Uses specific dependency versions from `requirements.txt`
- Optimized with `.dockerignore` to exclude unnecessary files

## Production Deployment Recommendations

### AWS ECS/EKS Secret Management
For handling sensitive environment variables in production:

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets into containers
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secure secret handling

### Production WSGI Server
The Flask development server is not suitable for production. Consider using a production WSGI server like:
- Gunicorn
- uWSGI  
- Waitress

### Health Check
Add a health check endpoint to your application for container orchestration platforms:

```bash
# Example health check
curl http://localhost:5000/
```

## Troubleshooting

### Port Already in Use
If port 5000 is already in use, run the container on a different port:
```bash
docker run -p 8080:5000 flask-app
```

### Container Permissions
The application runs as a non-root user (`appuser`) for security. If you need to modify files inside the container, ensure proper ownership:
```bash
# Files should be owned by appuser:appuser
```

### Logs
To view container logs:
```bash
docker logs <container-id>
```