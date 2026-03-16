# Docker Deployment Guide for Flask Application

## Overview

This Flask web application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Application Details

- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Framework:** Flask 3.0.0
- **Default Port:** 5000
- **User:** Non-root user (appuser)

## Building the Docker Image

To build the Docker image locally:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run

```bash
docker run -p 5000:5000 flask-app
```

Access the application at: `http://localhost:5000`

### Run with Custom Configuration

You can override the default configuration using environment variables:

```bash
docker run -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable/disable Flask debug mode (use `False` for production) | `False` | No |

**Note:** All environment variables have sensible defaults and are optional.

## Application Routes

- `/` - Home page with HTML template
- `/api/hello` - JSON API endpoint
- `/about` - Simple about page

## Production Deployment Recommendations

### 1. Use a Production WSGI Server

The current Dockerfile uses Flask's built-in development server. For production, consider using Gunicorn:

**Update requirements.txt:**
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

**Update Dockerfile CMD:**
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

### 2. Health Check Configuration

For AWS ECS/EKS, configure health checks:

**ECS Task Definition:**
```json
"healthCheck": {
  "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
  "interval": 30,
  "timeout": 5,
  "retries": 3,
  "startPeriod": 60
}
```

**Kubernetes:**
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

### 3. Secret Management

For sensitive configuration, use AWS services:

- **ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/enable-kms.html)

Example ECS task definition with Secrets Manager:
```json
"secrets": [
  {
    "name": "SECRET_KEY",
    "valueFrom": "arn:aws:secretsmanager:region:account-id:secret:secret-name"
  }
]
```

### 4. Logging

The application logs to stdout/stderr by default, which is compatible with:
- Docker logs: `docker logs <container-id>`
- AWS CloudWatch Logs (ECS/EKS)
- AWS App Runner logs

## AWS Deployment Options

### Amazon ECS (Elastic Container Service)

1. Push image to Amazon ECR
2. Create ECS task definition with the image
3. Deploy to ECS Fargate or EC2 cluster
4. Configure Application Load Balancer for traffic distribution

### Amazon EKS (Elastic Kubernetes Service)

1. Push image to Amazon ECR
2. Create Kubernetes deployment manifest
3. Deploy to EKS cluster
4. Expose via Kubernetes Service and Ingress

### AWS App Runner

1. Push image to Amazon ECR
2. Create App Runner service
3. App Runner automatically handles load balancing and scaling

## Testing the Container

### Test locally:
```bash
# Start the container
docker run -d -p 5000:5000 --name flask-test flask-app

# Test the home page
curl http://localhost:5000/

# Test the API endpoint
curl http://localhost:5000/api/hello

# View logs
docker logs flask-test

# Stop and remove
docker stop flask-test
docker rm flask-test
```

## Troubleshooting

### Container won't start
- Check logs: `docker logs <container-id>`
- Verify port is not already in use: `netstat -an | grep 5000`

### Application not accessible
- Ensure port mapping is correct: `-p host_port:container_port`
- Verify firewall rules allow traffic on the specified port
- Check container is running: `docker ps`

### Permission issues
- The application runs as non-root user `appuser`
- Ensure any mounted volumes have appropriate permissions

## Security Considerations

1. **Non-root User:** Application runs as `appuser` (non-root) for security
2. **Debug Mode:** Disabled by default in production
3. **Secrets:** Never hardcode secrets in the image - use AWS Secrets Manager
4. **Updates:** Regularly update base image and dependencies for security patches

## Support

For issues or questions about containerization, refer to the AWS documentation:
- [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Amazon EKS Documentation](https://docs.aws.amazon.com/eks/)
- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
