# Flask Application - Docker Guide

This guide provides instructions for running the Flask application in a Docker container.

## Docker Image Information

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9.x
- **Application Port**: 5000 (default)
- **Non-root User**: `appuser`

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

The application supports the following optional environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_DEBUG` | Enable/disable Flask debug mode | `False` | No |
| `FLASK_PORT` | Port number for the application | `5000` | No |
| `FLASK_HOST` | Host address to bind to | `0.0.0.0` | No |

### Example with Environment Variables
```bash
# Run in production mode on port 8080
docker run -p 8080:8080 -e FLASK_PORT=8080 -e FLASK_DEBUG=False flask-app

# Run in debug mode
docker run -p 5000:5000 -e FLASK_DEBUG=True flask-app
```

## Application Routes

- **GET /** - Home page with HTML template
- **GET /about** - Simple about page  
- **GET /api/hello** - JSON API endpoint

## Health Check

The container includes a built-in health check that:
- Checks every 30 seconds
- Has a 10-second timeout
- Allows 5 seconds for the application to start
- Retries 3 times before marking as unhealthy

## Security Features

- Runs as non-root user (`appuser`)
- Minimal base image with only required dependencies
- No sensitive information in environment variables

## AWS Deployment Recommendations

### Amazon ECS
```json
{
  "family": "flask-app",
  "taskDefinition": {
    "containerDefinitions": [
      {
        "name": "flask-app",
        "image": "flask-app:latest",
        "portMappings": [
          {
            "containerPort": 5000,
            "protocol": "tcp"
          }
        ],
        "environment": [
          {
            "name": "FLASK_DEBUG",
            "value": "False"
          }
        ],
        "healthCheck": {
          "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
          "interval": 30,
          "timeout": 10,
          "retries": 3,
          "startPeriod": 5
        }
      }
    ]
  }
}
```

### Secret Management
For production deployments, use AWS services for secret management:
- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

## Troubleshooting

### Container Won't Start
1. Check if the port is already in use
2. Verify environment variable values
3. Check container logs: `docker logs <container-id>`

### Health Check Failing
1. Ensure the application is responding on the expected port
2. Check if curl is available in the container
3. Verify the health check URL is correct

### Permission Issues
The application runs as `appuser` (non-root). If you need to modify files or permissions, you may need to adjust the Dockerfile accordingly.

## Development

### Local Development with Docker
```bash
# Build and run for development
docker build -t flask-app-dev .
docker run -p 5000:5000 -e FLASK_DEBUG=True flask-app-dev

# Mount local code for development (optional)
docker run -p 5000:5000 -v $(pwd):/app flask-app-dev
```

### Logs
```bash
# View container logs
docker logs <container-name>

# Follow logs
docker logs -f <container-name>
```