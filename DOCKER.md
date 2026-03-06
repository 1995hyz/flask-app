# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

Build the Docker image using the following command:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables (Optional)

The application supports the following optional environment variables for configuration:

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode | No | true (in code) |
| `FLASK_HOST` | Host address for Flask to bind to | No | 0.0.0.0 |
| `FLASK_PORT` | Port number for Flask application | No | 5000 |

**Note:** For production deployments, it is strongly recommended to set `FLASK_DEBUG=false`.

## Secret Management

For production deployments on AWS, use the following services to manage sensitive environment variables:

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets into ECS task definitions
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

## Accessing the Application

Once the container is running, access the application at:

- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Remove the Container
```bash
docker rm flask-app
```

### Remove the Image
```bash
docker rmi flask-app:latest
```

## Production Considerations

⚠️ **Important**: The current setup uses Flask's built-in development server, which is not suitable for production use.

### Recommended Production Setup

For production deployments, consider using a production-grade WSGI server such as:

1. **Gunicorn** (Recommended for most use cases)
   ```bash
   # Add to requirements.txt
   gunicorn==21.2.0
   
   # Update CMD in Dockerfile
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
   ```

2. **uWSGI** (Alternative option)
   ```bash
   # Add to requirements.txt
   uwsgi==2.0.23
   
   # Update CMD in Dockerfile
   CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4"]
   ```

### Additional Production Recommendations

- **Disable Debug Mode**: Set `FLASK_DEBUG=false` or remove debug mode from code
- **Use Environment Variables**: Externalize all configuration using environment variables
- **Health Checks**: Implement health check endpoints for container orchestration
- **Logging**: Configure structured logging to stdout/stderr for container log aggregation
- **Resource Limits**: Set appropriate CPU and memory limits in your container orchestration platform
- **Security**: Keep dependencies updated and scan images for vulnerabilities regularly

## Security

- The container runs as a non-root user (`appuser`) for enhanced security
- Port 5000 is exposed for HTTP traffic
- No sensitive data is embedded in the image

## Troubleshooting

### Container Fails to Start
- Check logs: `docker logs flask-app`
- Verify port 5000 is not already in use: `netstat -an | grep 5000`

### Cannot Access Application
- Ensure port mapping is correct: `-p 5000:5000`
- Check if container is running: `docker ps`
- Verify firewall rules allow traffic on port 5000

### Permission Issues
- The application runs as `appuser` (non-root)
- Ensure file permissions are correct if mounting volumes

## Support

For issues related to:
- **Application Code**: Review the application source code and logs
- **Docker Build**: Check the Dockerfile and build logs
- **Container Runtime**: Verify Docker installation and configuration
