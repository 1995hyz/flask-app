# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root directory:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

Run the container with default settings:

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Custom Port Mapping

Map the container port to a different host port:

```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

Access the application at `http://localhost:8080`

## Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default | Example |
|----------|-------------|---------|---------|
| `FLASK_ENV` | Flask environment mode | `production` | `production` or `development` |
| `FLASK_DEBUG` | Enable Flask debug mode | `0` (disabled) | `0` (disabled) or `1` (enabled) |
| `FLASK_PORT` | Port the Flask app listens on | `5000` | `5000` |

### Running with Environment Variables

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_ENV=production \
  -e FLASK_DEBUG=0 \
  -e FLASK_PORT=5000 \
  --name flask-app \
  flask-app:latest
```

## Container Management

### View Container Logs

```bash
docker logs flask-app
```

### Follow Container Logs in Real-time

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

## Application Endpoints

Once the container is running, the following endpoints are available:

- **Home Page**: `http://localhost:5000/`
- **API Endpoint**: `http://localhost:5000/api/hello`
- **About Page**: `http://localhost:5000/about`

## Testing the Application

### Test the Home Page

```bash
curl http://localhost:5000/
```

### Test the API Endpoint

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Security Considerations

### Secret Management

For production deployments on AWS, use secure secret management:

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets as environment variables
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

### Non-Root User

The container runs as a non-root user (`appuser`) for enhanced security.

## Production Deployment Recommendations

### Using a Production WSGI Server

For production deployments with higher traffic, consider using Gunicorn:

1. Add Gunicorn to `requirements.txt`:
   ```
   gunicorn==21.2.0
   ```

2. Update the Dockerfile CMD:
   ```dockerfile
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
   ```

3. Rebuild the image and deploy

### Health Checks

Add a health check to your Docker run command:

```bash
docker run -d \
  -p 5000:5000 \
  --name flask-app \
  --health-cmd="curl -f http://localhost:5000/ || exit 1" \
  --health-interval=30s \
  --health-timeout=10s \
  --health-retries=3 \
  flask-app:latest
```

## Troubleshooting

### Container Won't Start

Check the container logs:
```bash
docker logs flask-app
```

### Port Already in Use

If port 5000 is already in use, map to a different port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

### Permission Issues

The container runs as `appuser`. Ensure all application files have appropriate permissions.

## Image Details

- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9.25
- **Application Port**: 5000
- **User**: appuser (non-root)
- **Working Directory**: /app

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
