# Flask Application - Docker Guide

This document provides instructions for running the containerized Flask application.

## Container Information

- **Base Image:** Amazon Linux 2023
- **Application:** Flask web application
- **Port:** 5000
- **User:** appuser (non-root)

## Quick Start

### Build the Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name my-flask-app flask-app
```

### Access the Application
- Home page: http://localhost:5000
- About page: http://localhost:5000/about
- API endpoint: http://localhost:5000/api/hello

## Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask application | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application | `5000` | No |
| `FLASK_DEBUG` | Enable Flask debug mode | `False` | No |

### Running with Environment Variables
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name my-flask-app \
  flask-app
```

## Application Features

- **Home Page:** HTML template with interactive API testing
- **JSON API:** RESTful endpoint at `/api/hello`
- **About Page:** Simple informational page
- **Static Content:** CSS styling included in templates

## Health Check

To verify the application is running correctly:
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Deployment

### AWS ECS Deployment
When deploying to AWS ECS, consider:

1. **Secrets Management:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive environment variables
2. **Logging:** Application logs are sent to stdout/stderr for container log collection
3. **Networking:** Configure security groups to allow traffic on the configured port
4. **Resource Limits:** Set appropriate CPU and memory limits in task definitions

### AWS EKS Deployment  
For Kubernetes deployments:

1. **Secrets:** Use Kubernetes Secrets or [AWS Secrets Manager integration](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)
2. **Config Maps:** Use ConfigMaps for non-sensitive configuration
3. **Service Mesh:** Consider using AWS App Mesh for service-to-service communication

## Troubleshooting

### Container Won't Start
Check container logs:
```bash
docker logs my-flask-app
```

### Port Binding Issues
Ensure the port is not already in use:
```bash
netstat -tulpn | grep :5000
```

### Permission Issues
The application runs as non-root user `appuser` for security. If you need to modify files within the container, use:
```bash
docker exec -it --user root my-flask-app /bin/bash
```

## Development

For development, you can mount the source code:
```bash
docker run -d \
  -p 5000:5000 \
  -v $(pwd):/app \
  -e FLASK_DEBUG=true \
  --name dev-flask-app \
  flask-app
```

## Security Considerations

- Application runs as non-root user `appuser`
- No sensitive data is hardcoded in the image
- Debug mode is disabled by default in production
- Use environment variables or AWS services for secrets management