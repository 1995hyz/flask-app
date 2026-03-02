# Flask Application - Docker Guide

This document provides instructions for building and running the Flask application in a Docker container.

## Docker Image Information

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: Non-root user (`appuser`)

## Building the Docker Image

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run

```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### With Environment Variables

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app
```

## Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_HOST` | Host interface for Flask to bind to | No | `0.0.0.0` |
| `FLASK_PORT` | Port number for Flask application | No | `5000` |
| `FLASK_DEBUG` | Enable Flask debug mode (true/false) | No | `true` |

## Application Endpoints

Once the container is running, the following endpoints are available:

- **Home Page**: `http://localhost:5000/`
- **About Page**: `http://localhost:5000/about`
- **API Endpoint**: `http://localhost:5000/api/hello`

## Health Check

You can verify the application is running by making a request to the health endpoint:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Container Management

### View Logs
```bash
docker logs flask-app
```

### Stop Container
```bash
docker stop flask-app
```

### Remove Container
```bash
docker rm flask-app
```

## Production Deployment Considerations

### Security
- **Secrets Management**: For production deployments, use [AWS ECS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) or [EKS Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) for sensitive environment variables
- **FLASK_DEBUG**: Always set to `false` in production environments

### Resource Limits
Consider setting appropriate CPU and memory limits:

```bash
docker run -d \
  --memory=512m \
  --cpus=0.5 \
  -p 5000:5000 \
  flask-app
```

### Production Server
This container uses Flask's built-in development server. For production workloads, consider:
- Using a production WSGI server (Gunicorn, uWSGI)
- Implementing proper health checks
- Adding reverse proxy (nginx, ALB)

### AWS ECS Task Definition Example

```json
{
  "family": "flask-app",
  "taskRoleArn": "arn:aws:iam::account:role/ecsTaskRole",
  "executionRoleArn": "arn:aws:iam::account:role/ecsTaskExecutionRole",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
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
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/flask-app",
          "awslogs-region": "us-west-2",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

## Troubleshooting

### Container Won't Start
1. Check container logs: `docker logs flask-app`
2. Verify port availability: `netstat -ln | grep 5000`
3. Check if image was built successfully: `docker images | grep flask-app`

### Application Not Accessible
1. Ensure port mapping is correct: `-p 5000:5000`
2. Verify Flask is binding to `0.0.0.0` not `127.0.0.1`
3. Check firewall/security group settings in cloud environments

### Performance Issues
1. Monitor container resources: `docker stats flask-app`
2. Check application logs for errors
3. Consider scaling horizontally with multiple container instances