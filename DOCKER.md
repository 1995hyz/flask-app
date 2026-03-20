# Docker Deployment Guide for Flask Application

## Overview
This Flask application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Container Details

### Base Image
- **Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **User**: Non-root user `appuser` for enhanced security

### Exposed Ports
- **Port 5000**: Flask web application HTTP port

## Environment Variables

The following environment variables can be configured to customize the application behavior:

| Variable | Description | Required | Default | Example |
|----------|-------------|----------|---------|---------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode (true/false). **Should be false in production.** | No | `False` | `False` |
| `FLASK_PORT` | Port number for the Flask application to listen on | No | `5000` | `8080` |
| `FLASK_HOST` | Host address for the Flask application to bind to | No | `0.0.0.0` | `0.0.0.0` |

### Security Note
⚠️ **IMPORTANT**: Always set `FLASK_DEBUG=False` in production environments. Debug mode should only be enabled during development.

## Building the Docker Image

```bash
docker build -t flask-app:latest .
```

## Running the Container Locally

### Basic Run
```bash
docker run -p 5000:5000 flask-app:latest
```

### Run with Custom Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app:latest
```

### Run in Detached Mode
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

## Testing the Application

Once the container is running, you can test the application:

### Home Page
```bash
curl http://localhost:5000/
```

### API Endpoint
```bash
curl http://localhost:5000/api/hello
```
Expected response:
```json
{"message": "Hello from Flask API!"}
```

### About Page
```bash
curl http://localhost:5000/about
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The current setup uses Flask's built-in development server. For production, consider using a production-grade WSGI server like:
- **Gunicorn** (recommended for most use cases)
- **uWSGI**
- **Waitress**

#### Example with Gunicorn
Add to `requirements.txt`:
```
gunicorn==21.2.0
```

Update Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

### 2. Health Check Configuration
For AWS ECS/EKS, configure health checks:
- **Path**: `/` or `/api/hello`
- **Port**: 5000 (or your configured `FLASK_PORT`)
- **Protocol**: HTTP
- **Healthy threshold**: 2
- **Unhealthy threshold**: 3
- **Timeout**: 5 seconds
- **Interval**: 30 seconds

### 3. Resource Limits
Recommended container resource allocation:
- **CPU**: 256-512 CPU units (0.25-0.5 vCPU)
- **Memory**: 512-1024 MB
- **Adjust based on your application's actual load**

### 4. Logging
The application logs are sent to stdout/stderr and will be automatically captured by:
- **AWS ECS**: CloudWatch Logs
- **AWS EKS**: CloudWatch Container Insights or your logging solution
- **Docker**: `docker logs <container-id>`

### 5. Secret Management
For handling sensitive environment variables (API keys, database credentials, etc.):
- **AWS ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **AWS EKS**: Use [AWS Secrets Manager or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

## AWS Deployment Options

### Amazon ECS (Elastic Container Service)
1. Push image to Amazon ECR
2. Create ECS task definition with environment variables
3. Configure service with load balancer
4. Set up auto-scaling policies

### Amazon EKS (Elastic Kubernetes Service)
1. Push image to Amazon ECR
2. Create Kubernetes deployment manifest
3. Configure service and ingress
4. Set up horizontal pod autoscaling

### AWS App Runner
1. Push image to Amazon ECR
2. Create App Runner service
3. Configure environment variables
4. App Runner handles auto-scaling automatically

## Troubleshooting

### Container Fails to Start
1. Check logs: `docker logs <container-id>`
2. Verify environment variables are set correctly
3. Ensure port 5000 (or configured port) is not already in use

### Application Not Accessible
1. Verify port mapping: `-p <host-port>:<container-port>`
2. Check firewall rules and security groups
3. Ensure `FLASK_HOST` is set to `0.0.0.0` (not `127.0.0.1`)

### Permission Issues
The application runs as non-root user `appuser`. If you need to modify files at runtime, ensure proper permissions are set during the build process.

## Container Image Size
The final image size is optimized by:
- Using Amazon Linux 2023 as the base image
- Cleaning DNF cache after package installation
- Using `.dockerignore` to exclude unnecessary files
- Installing only production dependencies

## Support and Resources
- [AWS Transform Documentation](https://docs.aws.amazon.com/transform/)
- [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Amazon EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Flask Documentation](https://flask.palletsprojects.com/)
