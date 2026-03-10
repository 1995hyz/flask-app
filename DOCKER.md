# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been containerized using Docker with Amazon Linux 2023 as the base image. The application runs as a non-root user (appuser) for enhanced security.

## Application Details
- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9
- **Framework:** Flask 3.0.0
- **Default Port:** 5000
- **User:** appuser (non-root)

## Building the Docker Image

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run (Development)
```bash
docker run -p 5000:5000 flask-app
```

Access the application at: http://localhost:5000

### Production Run (Recommended)
```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=False \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  --name flask-app-container \
  flask-app
```

### Run with Custom Port
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  --name flask-app-container \
  flask-app
```

## Environment Variables

The application supports the following environment variables for configuration:

| Variable | Description | Required | Default | Example |
|----------|-------------|----------|---------|---------|
| `FLASK_PORT` | Port number for the Flask application to listen on | No | 5000 | 8080 |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | No | False | False |
| `FLASK_HOST` | Host address for Flask to bind to (0.0.0.0 for container access) | No | 0.0.0.0 | 0.0.0.0 |

**⚠️ Important:** Always set `FLASK_DEBUG=False` in production environments for security and performance.

## Available Routes

- **`/`** - Home page with HTML template
- **`/about`** - Simple about page
- **`/api/hello`** - JSON API endpoint

## Container Management

### View Container Logs
```bash
docker logs flask-app-container
```

### View Real-time Logs
```bash
docker logs -f flask-app-container
```

### Stop the Container
```bash
docker stop flask-app-container
```

### Remove the Container
```bash
docker rm flask-app-container
```

### Access Container Shell
```bash
docker exec -it flask-app-container /bin/bash
```

## Health Check

Test if the application is running:
```bash
curl http://localhost:5000/
curl http://localhost:5000/api/hello
```

Expected response from `/api/hello`:
```json
{"message": "Hello from Flask API!"}
```

## AWS Deployment

### Amazon ECS Deployment

#### Task Definition Example
```json
{
  "family": "flask-app",
  "containerDefinitions": [
    {
      "name": "flask-app",
      "image": "<your-ecr-repo>/flask-app:latest",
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
        },
        {
          "name": "FLASK_HOST",
          "value": "0.0.0.0"
        },
        {
          "name": "FLASK_PORT",
          "value": "5000"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/flask-app",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ],
  "requiresCompatibilities": ["FARGATE"],
  "networkMode": "awsvpc",
  "cpu": "256",
  "memory": "512"
}
```

### Amazon EKS Deployment

#### Kubernetes Deployment Example
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: flask-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: flask-app
  template:
    metadata:
      labels:
        app: flask-app
    spec:
      containers:
      - name: flask-app
        image: <your-ecr-repo>/flask-app:latest
        ports:
        - containerPort: 5000
        env:
        - name: FLASK_DEBUG
          value: "False"
        - name: FLASK_HOST
          value: "0.0.0.0"
        - name: FLASK_PORT
          value: "5000"
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
---
apiVersion: v1
kind: Service
metadata:
  name: flask-app-service
spec:
  type: LoadBalancer
  selector:
    app: flask-app
  ports:
  - protocol: TCP
    port: 80
    targetPort: 5000
```

## Security Considerations

### Secret Management
For production deployments with sensitive configuration:

- **ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/enable-kms.html) for secret management

### Best Practices
1. **Never hardcode secrets** in the Dockerfile or application code
2. **Disable debug mode** in production (`FLASK_DEBUG=False`)
3. **Use HTTPS** with a reverse proxy (ALB, API Gateway, or Ingress)
4. **Implement rate limiting** for API endpoints
5. **Regular security updates** - rebuild images with updated base image and dependencies

## Production Recommendations

### Use a Production WSGI Server
The built-in Flask development server is not suitable for production. Consider using Gunicorn:

1. Add to `requirements.txt`:
```
gunicorn==21.2.0
```

2. Update Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

3. Update environment variables:
```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=False \
  --name flask-app-container \
  flask-app
```

### Resource Limits
Set appropriate CPU and memory limits based on your workload:
```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=False \
  --memory="512m" \
  --cpus="0.5" \
  --name flask-app-container \
  flask-app
```

## Troubleshooting

### Container Won't Start
1. Check logs: `docker logs flask-app-container`
2. Verify port is not in use: `netstat -an | grep 5000`
3. Ensure image built successfully: `docker images | grep flask-app`

### Application Not Accessible
1. Verify container is running: `docker ps`
2. Check port mapping: `docker port flask-app-container`
3. Test from inside container: `docker exec flask-app-container curl localhost:5000`

### Permission Issues
The application runs as non-root user `appuser`. If you need to modify files at runtime, ensure proper permissions are set in the Dockerfile.

## Image Size Optimization

Current image includes only production dependencies. To further optimize:
1. Use multi-stage builds for larger applications
2. Remove unnecessary system packages
3. Use `.dockerignore` to exclude unnecessary files (already configured)

## Support and Documentation

- **Flask Documentation:** https://flask.palletsprojects.com/
- **Docker Documentation:** https://docs.docker.com/
- **AWS ECS Documentation:** https://docs.aws.amazon.com/ecs/
- **AWS EKS Documentation:** https://docs.aws.amazon.com/eks/

## Version Information

- **Dockerfile Version:** 1.0
- **Python:** 3.9.25
- **Flask:** 3.0.0
- **Werkzeug:** 3.0.1
- **Base Image:** Amazon Linux 2023
