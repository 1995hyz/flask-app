# Docker Deployment Guide for Flask Application

## Overview

This document provides instructions for building, running, and deploying the Flask application using Docker.

## Container Image Details

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: Non-root user (`appuser`)

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables

```bash
docker run -d -p 5000:5000 \
  -e FLASK_DEBUG=False \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Required | Default | Example |
|----------|-------------|----------|---------|---------|
| `FLASK_DEBUG` | Enable/disable Flask debug mode | No | `False` | `True` or `False` |
| `FLASK_HOST` | Host address for Flask to bind to | No | `0.0.0.0` | `0.0.0.0` |
| `FLASK_PORT` | Port number for Flask application | No | `5000` | `8080` |

### Environment Variable Notes

- **FLASK_DEBUG**: Set to `False` in production environments. Debug mode should only be enabled during development.
- **FLASK_HOST**: Keep as `0.0.0.0` to allow the container to accept connections from any network interface.
- **FLASK_PORT**: If you change this, ensure the Docker port mapping matches (e.g., `-p 8080:8080` if `FLASK_PORT=8080`).

## Accessing the Application

Once the container is running, access the application at:

- **Home Page**: http://localhost:5000/
- **API Endpoint**: http://localhost:5000/api/hello
- **About Page**: http://localhost:5000/about

## Health Check

You can verify the application is running by sending a request to the root endpoint:

```bash
curl http://localhost:5000/
```

Or test the API endpoint:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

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

## Production Deployment Recommendations

### 1. Use a Production WSGI Server

The Flask built-in development server is not suitable for production. Consider using:

- **Gunicorn** (recommended for most use cases)
- **uWSGI**
- **Waitress**

#### Example: Using Gunicorn

Update `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

Update the Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

### 2. Security Best Practices

- ✅ **Non-root user**: The container already runs as `appuser` (non-root)
- ✅ **No secrets in image**: No hardcoded credentials detected
- ⚠️ **Secret management**: For production, use AWS Secrets Manager or Parameter Store
  - [ECS Secrets Management](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
  - [EKS Secrets Management](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

### 3. Logging

The application logs to stdout/stderr, which is compatible with:
- `docker logs` command
- AWS ECS/Fargate (CloudWatch Logs)
- AWS EKS (CloudWatch Container Insights)
- Other container orchestration platforms

### 4. Resource Limits

When deploying to production, set appropriate resource limits:

```bash
docker run -d -p 5000:5000 \
  --memory="512m" \
  --cpus="0.5" \
  --name flask-app \
  flask-app:latest
```

## AWS Deployment

### Amazon ECS/Fargate

1. Push the image to Amazon ECR:
```bash
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
docker tag flask-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
```

2. Create an ECS task definition with:
   - Container port: 5000
   - Environment variables as needed
   - CloudWatch Logs for log collection

### Amazon EKS

1. Push the image to Amazon ECR (same as above)

2. Create a Kubernetes deployment:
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
        - name: FLASK_DEBUG
          value: "False"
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

## Troubleshooting

### Container Fails to Start

1. Check container logs:
```bash
docker logs flask-app
```

2. Verify the image was built correctly:
```bash
docker images | grep flask-app
```

3. Test the container interactively:
```bash
docker run -it --rm flask-app:latest /bin/bash
```

### Port Already in Use

If port 5000 is already in use, map to a different host port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

Then access the application at http://localhost:8080/

### Permission Issues

The container runs as a non-root user (`appuser`). If you encounter permission issues with mounted volumes, ensure the host directory has appropriate permissions.

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Amazon ECR Documentation](https://docs.aws.amazon.com/ecr/)
