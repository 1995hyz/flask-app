# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building and running the containerized Flask application.

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root directory:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

Run the container with default settings:

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Custom Configuration

You can customize the application behavior using environment variables:

```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Host address to bind the Flask application | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for the Flask application | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (use `false` in production) | `False` | No |

### Security Note for Environment Variables

⚠️ **Important:** For production deployments on AWS, use secure secret management:

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets as environment variables
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for sensitive data

Do not hardcode sensitive values in environment variables or configuration files.

## Exposed Ports

- **Port 5000**: Flask web application HTTP port (default)

## Accessing the Application

Once the container is running, access the application at:

- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

If you changed the port using `FLASK_PORT`, adjust the URL accordingly.

## Container Management

### View Container Logs

```bash
docker logs flask-app
```

### Follow Logs in Real-time

```bash
docker logs -f flask-app
```

### Stop the Container

```bash
docker stop flask-app
```

### Remove the Container

```bash
docker rm flask-app
```

### Restart the Container

```bash
docker restart flask-app
```

## Health Check

Verify the application is running correctly:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server

The Flask development server is not suitable for production. Consider using:

- **Gunicorn**: Popular Python WSGI HTTP server
- **uWSGI**: Full-featured application server

Example Dockerfile modification for Gunicorn:

```dockerfile
# Add to requirements.txt
gunicorn==21.2.0

# Change CMD in Dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

### 2. Disable Debug Mode

Always set `FLASK_DEBUG=false` in production environments.

### 3. Use Environment-Specific Configuration

Separate configuration for development, staging, and production environments.

### 4. Implement Health Checks

Add health check endpoints for container orchestration platforms:

```python
@app.route('/health')
def health():
    return jsonify({'status': 'healthy'}), 200
```

### 5. Configure Logging

Ensure logs are sent to stdout/stderr for container log aggregation:

```python
import logging
logging.basicConfig(level=logging.INFO)
```

## Troubleshooting

### Container Fails to Start

1. Check container logs:
   ```bash
   docker logs flask-app
   ```

2. Verify port availability:
   ```bash
   netstat -an | grep 5000
   ```

3. Ensure no port conflicts with other services

### Application Not Accessible

1. Verify container is running:
   ```bash
   docker ps | grep flask-app
   ```

2. Check port mapping:
   ```bash
   docker port flask-app
   ```

3. Test from within the container:
   ```bash
   docker exec flask-app curl http://localhost:5000/api/hello
   ```

### Permission Issues

The application runs as a non-root user (`appuser`) for security. If you encounter permission issues with mounted volumes, ensure proper ownership:

```bash
chown -R 1000:1000 /path/to/volume
```

## Security Considerations

1. **Non-Root User**: The container runs as `appuser` (non-root) for enhanced security
2. **No Hardcoded Secrets**: Use AWS Secrets Manager or environment variables for sensitive data
3. **Debug Mode**: Always disabled in production (`FLASK_DEBUG=False`)
4. **Network Isolation**: Use Docker networks to isolate containers
5. **Image Scanning**: Regularly scan the image for vulnerabilities

## AWS Deployment

### Amazon ECS

Deploy using ECS task definitions with the following configuration:

```json
{
  "containerDefinitions": [{
    "name": "flask-app",
    "image": "flask-app:latest",
    "portMappings": [{
      "containerPort": 5000,
      "protocol": "tcp"
    }],
    "environment": [
      {"name": "FLASK_DEBUG", "value": "false"}
    ],
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "/ecs/flask-app",
        "awslogs-region": "us-east-1",
        "awslogs-stream-prefix": "ecs"
      }
    }
  }]
}
```

### Amazon EKS

Deploy using Kubernetes manifests:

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
        image: flask-app:latest
        ports:
        - containerPort: 5000
        env:
        - name: FLASK_DEBUG
          value: "false"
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

## Support

For issues or questions related to the containerization:
- Review Docker logs for error messages
- Verify environment variable configuration
- Check network connectivity and port availability
- Ensure sufficient system resources (CPU, memory)

## Version Information

- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9.25
- **Flask Version**: 3.0.0
- **Werkzeug Version**: 3.0.1
