# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building, running, and deploying the containerized Flask application.

## Image Information
- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: Non-root user (appuser)

## Building the Docker Image

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables
```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app:latest
```

### Access the Application
- **Home Page**: http://localhost:5000
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_PORT` | Port number for the Flask application to listen on | No | 5000 |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | No | True |

### Secret Management
For production deployments with sensitive environment variables, use:
- **ECS**: [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS**: [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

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

### Remove Image
```bash
docker rmi flask-app:latest
```

## Production Considerations

### ⚠️ Development Server Warning
The current Dockerfile uses Flask's built-in development server, which is **not suitable for production**. For production deployments, consider:

1. **Using Gunicorn** (recommended):
   ```dockerfile
   # Add to requirements.txt
   gunicorn==21.2.0
   
   # Update CMD in Dockerfile
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
   ```

2. **Using uWSGI**:
   ```dockerfile
   # Add to requirements.txt
   uwsgi==2.0.23
   
   # Update CMD in Dockerfile
   CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4"]
   ```

### Security Best Practices
- ✅ Runs as non-root user (appuser)
- ✅ Uses specific package versions
- ✅ Minimal base image (Amazon Linux 2023)
- ⚠️ Disable debug mode in production (`FLASK_DEBUG=False`)
- ⚠️ Use production WSGI server (Gunicorn/uWSGI)

### Health Check
Add a health check endpoint to your application and configure Docker health checks:

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/ || exit 1
```

## Troubleshooting

### Container Won't Start
1. Check logs: `docker logs flask-app`
2. Verify port 5000 is not already in use: `lsof -i :5000`
3. Ensure all dependencies are installed correctly

### Application Not Accessible
1. Verify container is running: `docker ps`
2. Check port mapping: `docker port flask-app`
3. Test from inside container: `docker exec flask-app curl http://localhost:5000`

### Permission Issues
The application runs as the `appuser` user. If you need to modify files at runtime, ensure proper permissions are set during the build process.

## AWS Deployment

### Amazon ECS
1. Push image to Amazon ECR
2. Create ECS task definition with:
   - Container port: 5000
   - Environment variables as needed
   - Health check configuration
3. Deploy to ECS service

### Amazon EKS
1. Push image to Amazon ECR
2. Create Kubernetes deployment manifest
3. Configure service to expose port 5000
4. Apply manifests to cluster

## Additional Resources
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
