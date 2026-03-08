# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been containerized using Docker with Amazon Linux 2023 as the base image. The application runs with Gunicorn as a production-ready WSGI server.

## Application Details
- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9.25
- **Web Framework**: Flask 3.0.0
- **WSGI Server**: Gunicorn 23.0.0
- **Default Port**: 5000
- **User**: Non-root user (appuser)

## Prerequisites
- Docker installed on your system
- Access to the Docker image `flask-app:latest`

## Building the Docker Image

To build the Docker image from the Dockerfile:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Custom Port Mapping
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables (Optional)
```bash
docker run -d \
  -p 5000:5000 \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for Flask application | 5000 | No |
| `FLASK_ENV` | Flask environment mode | production | No |

**Note**: The current Dockerfile uses Gunicorn with a fixed port (5000). To use a custom port, you would need to modify the CMD in the Dockerfile or override it at runtime.

## Accessing the Application

Once the container is running, access the application at:

- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### View Real-time Logs
```bash
docker logs -f flask-app
```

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

## Health Check

To verify the application is running correctly:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Deployment Considerations

### Gunicorn Configuration
The application runs with Gunicorn using the following configuration:
- **Workers**: 2 (adjust based on CPU cores: 2-4 × number of cores)
- **Bind Address**: 0.0.0.0:5000
- **Timeout**: 60 seconds

To customize Gunicorn settings, modify the CMD in the Dockerfile:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "--timeout", "120", "app:app"]
```

### Security Best Practices
- ✅ Application runs as non-root user (appuser)
- ✅ Debug mode is disabled in production
- ✅ Minimal base image (Amazon Linux 2023)
- ✅ No unnecessary packages installed

### Secret Management
For production deployments on AWS:
- **ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets as environment variables
- **EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secret handling

### Scaling Recommendations
- Use a load balancer (ALB/NLB) for distributing traffic
- Run multiple container instances for high availability
- Consider using ECS Service Auto Scaling or Kubernetes HPA
- Monitor container metrics (CPU, memory, request latency)

## Troubleshooting

### Container Fails to Start
1. Check container logs: `docker logs flask-app`
2. Verify port 5000 is not already in use: `netstat -an | grep 5000`
3. Ensure Docker has sufficient resources allocated

### Application Not Accessible
1. Verify container is running: `docker ps`
2. Check port mapping: `docker port flask-app`
3. Test from within container: `docker exec flask-app curl localhost:5000`

### Performance Issues
1. Increase Gunicorn workers in Dockerfile
2. Allocate more CPU/memory to container
3. Review application logs for bottlenecks

## AWS Deployment

### Amazon ECS
```bash
# Tag image for ECR
docker tag flask-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest

# Push to ECR
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
```

Create an ECS task definition with:
- **Container Port**: 5000
- **CPU**: 256 (0.25 vCPU)
- **Memory**: 512 MB
- **Health Check**: HTTP GET /api/hello

### Amazon EKS
Create a Kubernetes deployment:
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
        image: flask-app:latest
        ports:
        - containerPort: 5000
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
```

## Files in This Repository

- `Dockerfile` - Container build instructions
- `app.py` - Flask application code
- `requirements.txt` - Python dependencies
- `templates/` - HTML templates directory
- `.dockerignore` - Files excluded from Docker build context
- `DOCKER.md` - This documentation file

## Support and Maintenance

For issues or questions related to:
- **Application Code**: Review `app.py` and Flask documentation
- **Container Issues**: Check Docker logs and this documentation
- **AWS Deployment**: Refer to AWS ECS/EKS documentation

## Version Information

- **Dockerfile Version**: 1.0
- **Last Updated**: 2026-03-08
- **Python**: 3.9.25
- **Flask**: 3.0.0
- **Gunicorn**: 23.0.0
