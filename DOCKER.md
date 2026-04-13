# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been containerized and is ready for deployment to AWS ECS, EKS, or any Docker-compatible environment.

## Application Details
- **Application Type:** Python Flask Web Application
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Exposed Port:** 5000
- **User:** Non-root user (appuser)

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Access the Application
- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

### View Logs
```bash
docker logs flask-app
```

### Stop the Container
```bash
docker stop flask-app
docker rm flask-app
```

## Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask server to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask server to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `False` | No |

### Running with Custom Environment Variables
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The current Dockerfile uses Flask's built-in development server. For production, consider using Gunicorn or uWSGI:

**Option A: Using Gunicorn**
Add to `requirements.txt`:
```
gunicorn==21.2.0
```

Update the CMD in Dockerfile:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

**Option B: Using uWSGI**
Add to `requirements.txt`:
```
uwsgi==2.0.23
```

Update the CMD in Dockerfile:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### 2. Health Check Configuration
For AWS ECS/EKS, configure health checks:

**ECS Task Definition (JSON):**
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

**Kubernetes (K8s) Deployment:**
```yaml
livenessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3

readinessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 10
  periodSeconds: 5
  timeoutSeconds: 3
  failureThreshold: 3
```

### 3. Resource Limits
**ECS Task Definition:**
```json
{
  "memory": 512,
  "cpu": 256
}
```

**Kubernetes:**
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### 4. Logging
The application logs to stdout/stderr, which is automatically captured by:
- **ECS:** CloudWatch Logs
- **EKS:** CloudWatch Container Insights or your logging solution
- **Docker:** `docker logs` command

### 5. Security Best Practices
- ✅ Application runs as non-root user (appuser)
- ✅ Debug mode is disabled by default (FLASK_DEBUG=False)
- ✅ No secrets or credentials hardcoded in the image
- ⚠️ Ensure FLASK_DEBUG is set to False in production environments
- ⚠️ Use a production WSGI server (Gunicorn/uWSGI) instead of Flask's development server

## AWS Deployment

### Amazon ECS (Elastic Container Service)

1. **Push image to Amazon ECR:**
```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker tag flask-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
```

2. **Create ECS Task Definition** with the image URI and environment variables
3. **Create ECS Service** with desired count and load balancer configuration

### Amazon EKS (Elastic Kubernetes Service)

1. **Push image to Amazon ECR** (same as above)

2. **Create Kubernetes Deployment:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: flask-app
spec:
  replicas: 3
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
          value: "False"
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
```

3. **Create Kubernetes Service:**
```yaml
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

## Troubleshooting

### Container fails to start
```bash
# Check container logs
docker logs flask-app

# Run container interactively
docker run -it --rm flask-app /bin/bash
```

### Port already in use
```bash
# Use a different host port
docker run -d -p 8080:5000 --name flask-app flask-app
```

### Permission issues
The application runs as a non-root user (appuser). Ensure any mounted volumes have appropriate permissions.

## Application Routes

- **GET /** - Home page with HTML template and API test button
- **GET /about** - Simple about page
- **GET /api/hello** - JSON API endpoint returning `{"message": "Hello from Flask API!"}`

## Dependencies

The application uses the following Python packages:
- Flask 3.0.0
- Werkzeug 3.0.1

All dependencies are installed during the Docker build process.

## Support and Documentation

For more information about deploying containerized applications on AWS:
- [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Amazon EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Amazon ECR Documentation](https://docs.aws.amazon.com/ecr/)
- [Flask Documentation](https://flask.palletsprojects.com/)
