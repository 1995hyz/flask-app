# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building, running, and deploying the containerized Flask application.

## Prerequisites
- Docker installed (version 20.10 or later recommended)
- AWS CLI configured (for ECR deployment)

## Building the Docker Image

Build the Docker image from the repository root:

```bash
docker build -t flask-app:latest .
```

## Running the Container Locally

### Basic Run
```bash
docker run -p 5000:5000 flask-app:latest
```

Access the application at: `http://localhost:5000`

### Run with Custom Configuration
```bash
docker run -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app:latest
```

## Environment Variables

The application supports the following environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Network interface Flask binds to (e.g., 0.0.0.0 for all interfaces) | `0.0.0.0` | No |
| `FLASK_PORT` | Port number Flask listens on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (set to 'true' or 'false') | `False` | No |

### Environment Variable Configuration Examples

**Development mode (with debug enabled):**
```bash
docker run -p 5000:5000 \
  -e FLASK_DEBUG=true \
  flask-app:latest
```

**Custom port:**
```bash
docker run -p 3000:3000 \
  -e FLASK_PORT=3000 \
  flask-app:latest
```

## Exposed Ports

- **Port 5000**: Flask web application HTTP port (default)

## Security Considerations

### Secrets Management
This application does not currently use secrets or credentials. If you need to add database connections, API keys, or other sensitive configuration in the future:

- **For ECS deployments**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets as environment variables
- **For EKS deployments**: Use [Kubernetes Secrets with AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/enable-kms.html)
- **Never hardcode secrets** in the Dockerfile or source code

### Non-Root User
The container runs as a non-root user (`appuser`) for enhanced security.

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The Flask built-in development server is not suitable for production. Use a production-grade WSGI server:

**Option A: Gunicorn (Recommended)**
```dockerfile
# Add to requirements.txt
gunicorn==21.2.0

# Update CMD in Dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

**Option B: uWSGI**
```dockerfile
# Add to requirements.txt
uwsgi==2.0.23

# Update CMD in Dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4"]
```

### 2. Disable Debug Mode
Ensure `FLASK_DEBUG=False` in production (this is the default).

### 3. Configure Health Checks

**For ECS Task Definitions:**
```json
"healthCheck": {
  "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
  "interval": 30,
  "timeout": 5,
  "retries": 3,
  "startPeriod": 60
}
```

**For Kubernetes:**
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

### 4. Resource Limits

**ECS Task Definition Example:**
```json
"memory": 512,
"cpu": 256
```

**Kubernetes Example:**
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

## Pushing to Amazon ECR

### 1. Authenticate Docker to ECR
```bash
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
```

### 2. Create ECR Repository (if not exists)
```bash
aws ecr create-repository --repository-name flask-app --region <region>
```

### 3. Tag the Image
```bash
docker tag flask-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
```

### 4. Push to ECR
```bash
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
```

## Deploying to AWS ECS

### Using AWS CLI
```bash
# Register task definition
aws ecs register-task-definition --cli-input-json file://task-definition.json

# Create or update service
aws ecs create-service \
  --cluster <cluster-name> \
  --service-name flask-app \
  --task-definition flask-app:1 \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[<subnet-ids>],securityGroups=[<sg-ids>],assignPublicIp=ENABLED}"
```

### Sample ECS Task Definition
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
      "image": "<account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "FLASK_HOST",
          "value": "0.0.0.0"
        },
        {
          "name": "FLASK_PORT",
          "value": "5000"
        },
        {
          "name": "FLASK_DEBUG",
          "value": "False"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/flask-app",
          "awslogs-region": "<region>",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

## Deploying to AWS EKS

### Sample Kubernetes Deployment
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
        image: <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
        ports:
        - containerPort: 5000
        env:
        - name: FLASK_HOST
          value: "0.0.0.0"
        - name: FLASK_PORT
          value: "5000"
        - name: FLASK_DEBUG
          value: "False"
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
- **Docker logs**: `docker logs <container-id>`
- **ECS CloudWatch Logs**: Automatically collected when configured
- **EKS**: Collected by container runtime and available via `kubectl logs`

## Troubleshooting

### Container won't start
```bash
# Check container logs
docker logs <container-id>

# Run interactively for debugging
docker run -it --entrypoint /bin/bash flask-app:latest
```

### Port already in use
```bash
# Use a different host port
docker run -p 8080:5000 flask-app:latest
```

### Permission issues
The container runs as non-root user `appuser`. Ensure any mounted volumes have appropriate permissions.

## Application Routes

Once running, the following routes are available:

- `GET /` - Home page with HTML template
- `GET /about` - About page
- `GET /api/hello` - JSON API endpoint

### Testing the API
```bash
# Test home page
curl http://localhost:5000/

# Test API endpoint
curl http://localhost:5000/api/hello
```

## Image Information

- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9.25
- **Flask Version**: 3.0.0
- **User**: appuser (non-root)
- **Working Directory**: /app

## Support and Documentation

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
