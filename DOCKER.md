# Flask Application - Docker Documentation

This document provides instructions for running and deploying the containerized Flask application.

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -p 5000:5000 flask-app
```

The application will be available at `http://localhost:5000`

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable debug mode (should be False in production) | `False` | No |

### Example with Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Application Routes

- `/` - Home page with HTML template
- `/about` - Simple about page  
- `/api/hello` - JSON API endpoint for health checks

## Health Check

The container includes a built-in health check that calls the `/api/hello` endpoint every 30 seconds.

## Security Features

- **Non-root User**: Application runs as `appuser` (non-root)
- **Minimal Base Image**: Uses Amazon Linux 2023 for security and performance
- **Production Ready**: Debug mode disabled by default
- **Health Monitoring**: Built-in health check endpoint

## AWS Deployment Considerations

### ECS Deployment
```json
{
  "containerDefinitions": [
    {
      "name": "flask-app",
      "image": "your-account.dkr.ecr.region.amazonaws.com/flask-app:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "FLASK_DEBUG",
          "value": "false"
        }
      ]
    }
  ]
}
```

### Load Balancer Target Group
- **Protocol**: HTTP
- **Port**: 5000  
- **Health Check Path**: `/api/hello`
- **Health Check Protocol**: HTTP

### Secret Management
For production deployments, use AWS services for secret management:
- **ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

## Performance Optimization

- **Multi-stage builds**: Consider using multi-stage builds for larger applications
- **Resource limits**: Set appropriate CPU and memory limits in your orchestrator
- **Logging**: Application logs to stdout/stderr for container orchestration compatibility

## Troubleshooting

### Common Issues

1. **Port Conflicts**: Ensure the host port is not already in use
2. **Permission Issues**: The application runs as non-root user `appuser`
3. **Health Check Failures**: Verify the `/api/hello` endpoint is accessible

### Debug Mode
For development only, enable debug mode:
```bash
docker run -p 5000:5000 -e FLASK_DEBUG=true flask-app
```

**⚠️ Warning**: Never enable debug mode in production environments.

## Container Registry

When pushing to AWS ECR:
```bash
# Tag for ECR
docker tag flask-app:latest your-account.dkr.ecr.region.amazonaws.com/flask-app:latest

# Push to ECR  
docker push your-account.dkr.ecr.region.amazonaws.com/flask-app:latest
```