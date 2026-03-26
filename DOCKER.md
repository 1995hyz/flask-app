# Docker Deployment Guide for Flask Application

## Overview

This document provides instructions for building, running, and deploying the containerized Flask web application.

## Application Details

- **Application Type:** Python Flask Web Application
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9.25
- **Flask Version:** 3.0.0
- **Default Port:** 5000

## Prerequisites

- Docker installed and running
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root directory:

```bash
docker build -t flask-app:latest .
```

The build process will:
1. Install Python 3.9 and pip
2. Create a non-root user (appuser)
3. Copy application files
4. Install Python dependencies from requirements.txt
5. Configure the application to run on port 5000

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables

```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app:latest
```

### Run in Interactive Mode (for testing)

```bash
docker run -it --rm -p 5000:5000 flask-app:latest
```

## Environment Variables

| Variable | Description | Required | Default Value |
|----------|-------------|----------|---------------|
| `FLASK_PORT` | Port number for Flask to listen on | No | 5000 |
| `FLASK_DEBUG` | Enable Flask debug mode (set to 'true' or 'false') | No | false |

**Important Notes:**
- Set `FLASK_DEBUG=false` in production environments
- The application binds to `0.0.0.0` to accept connections from outside the container
- Ensure the port mapping matches the `FLASK_PORT` value if changed

## Exposed Ports

- **5000/tcp** - Flask web application HTTP port (default)

## Application Endpoints

Once the container is running, the following endpoints are available:

- `http://localhost:5000/` - Home page with HTML template
- `http://localhost:5000/api/hello` - JSON API endpoint
- `http://localhost:5000/about` - About page

## Testing the Application

### Check Container Status

```bash
docker ps
```

### View Container Logs

```bash
docker logs flask-app
```

### Test the API Endpoint

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

### Access the Web Interface

Open your browser and navigate to:
```
http://localhost:5000
```

## Container Management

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

### View Container Resource Usage

```bash
docker stats flask-app
```

## Production Deployment Considerations

### WSGI Server

The Flask built-in development server is **not recommended for production**. Consider using a production-grade WSGI server:

**Option 1: Gunicorn (Recommended)**

Update `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

Update Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

**Option 2: uWSGI**

Update `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
uwsgi==2.0.23
```

Update Dockerfile CMD:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### Security Best Practices

1. **Secrets Management:**
   - Never hardcode secrets in the Dockerfile or source code
   - Use AWS Secrets Manager or Parameter Store for sensitive data
   - For ECS: [Secrets Management in ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
   - For EKS: [Secrets Management in EKS](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

2. **Disable Debug Mode:**
   - Always set `FLASK_DEBUG=false` in production
   - Debug mode exposes sensitive information and allows code execution

3. **Non-Root User:**
   - The container runs as `appuser` (non-root) for security
   - Do not modify the USER directive to run as root

### Resource Limits

When deploying to ECS or Kubernetes, configure appropriate resource limits:

**ECS Task Definition Example:**
```json
{
  "memory": 512,
  "cpu": 256,
  "essential": true
}
```

**Kubernetes Deployment Example:**
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Health Checks

**Docker Health Check:**

Add to Dockerfile:
```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/ || exit 1
```

**ECS Health Check:**
```json
{
  "healthCheck": {
    "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
    "interval": 30,
    "timeout": 5,
    "retries": 3,
    "startPeriod": 60
  }
}
```

**Kubernetes Liveness/Readiness Probes:**
```yaml
livenessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 30
  periodSeconds: 10
readinessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 5
  periodSeconds: 5
```

## AWS Deployment

### Amazon ECS Deployment

1. **Push to Amazon ECR:**

```bash
# Authenticate to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com

# Tag the image
docker tag flask-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest

# Push to ECR
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
```

2. **Create ECS Task Definition:**

```json
{
  "family": "flask-app",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "flask-app",
      "image": "<account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest",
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
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

### Amazon EKS Deployment

**Deployment YAML:**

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
        image: <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
        ports:
        - containerPort: 5000
        env:
        - name: FLASK_DEBUG
          value: "false"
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
  name: flask-app
spec:
  type: LoadBalancer
  ports:
  - port: 80
    targetPort: 5000
  selector:
    app: flask-app
```

## Logging

The application logs to stdout/stderr, which is compatible with:
- Docker logs (`docker logs`)
- AWS CloudWatch Logs (ECS)
- Kubernetes logging systems

Flask automatically logs requests and errors to stdout when running.

## Troubleshooting

### Container Won't Start

Check logs:
```bash
docker logs flask-app
```

Common issues:
- Port already in use: Change the host port mapping
- Permission issues: Ensure files are readable by appuser

### Application Not Accessible

1. Verify container is running:
```bash
docker ps | grep flask-app
```

2. Check port mapping:
```bash
docker port flask-app
```

3. Test from inside the container:
```bash
docker exec flask-app curl http://localhost:5000
```

### High Memory Usage

Monitor resource usage:
```bash
docker stats flask-app
```

Consider:
- Reducing worker processes (if using Gunicorn/uWSGI)
- Setting memory limits
- Investigating memory leaks in application code

## Support and Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Amazon ECR Documentation](https://docs.aws.amazon.com/ecr/)

## Version History

- **v1.0** - Initial containerization
  - Python 3.9.25 on Amazon Linux 2023
  - Flask 3.0.0
  - Configurable port and debug mode via environment variables
  - Non-root user execution
