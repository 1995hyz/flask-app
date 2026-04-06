# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been containerized and is ready for deployment. The container runs as a non-root user (appuser) and follows security best practices.

## Container Image Details
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9.25
- **Application Port:** 5000
- **User:** appuser (non-root)

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app:latest .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Access the Application
- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

### Stop the Container
```bash
docker stop flask-app
docker rm flask-app
```

## Environment Variables

The application supports the following environment variables for configuration:

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `PORT` | No | `5000` | Port number for the Flask application to listen on |
| `DEBUG` | No | `False` | Enable or disable Flask debug mode. Set to 'False' for production |

### Running with Custom Environment Variables

```bash
docker run -d \
  -p 8080:8080 \
  -e PORT=8080 \
  -e DEBUG=False \
  --name flask-app \
  flask-app:latest
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The current container uses Flask's built-in development server. For production, use a production-grade WSGI server:

#### Option A: Gunicorn (Recommended)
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

#### Option B: uWSGI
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

### 2. Security Best Practices
- ✅ Container runs as non-root user (appuser)
- ✅ Debug mode disabled by default
- ✅ No secrets or credentials in the image
- ⚠️ **Important:** Never set `DEBUG=True` in production environments

### 3. Secret Management
For production deployments with secrets or sensitive configuration:

- **AWS ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **AWS EKS:** Use [Kubernetes Secrets with AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

### 4. Health Checks
The application responds to HTTP requests on the root path (`/`), which can be used for health checks:

**Docker Health Check Example:**
```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/ || exit 1
```

**ECS Task Definition Health Check:**
```json
{
  "healthCheck": {
    "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
    "interval": 30,
    "timeout": 5,
    "retries": 3,
    "startPeriod": 10
  }
}
```

**Kubernetes Liveness/Readiness Probe:**
```yaml
livenessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 10
  periodSeconds: 30
readinessProbe:
  httpGet:
    path: /
    port: 5000
  initialDelaySeconds: 5
  periodSeconds: 10
```

## AWS Deployment Options

### Amazon ECS (Elastic Container Service)

1. **Push image to Amazon ECR:**
```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker tag flask-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
```

2. **Create ECS Task Definition** with the following configuration:
   - Image: `<account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest`
   - Port Mappings: Container port 5000
   - Environment Variables: Set `DEBUG=False`
   - CPU/Memory: 256 CPU units, 512 MB memory (adjust as needed)

3. **Create ECS Service** with Application Load Balancer for production traffic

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
        - name: PORT
          value: "5000"
        - name: DEBUG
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

## Logging

The application logs are sent to stdout/stderr and can be viewed using:

```bash
# Docker
docker logs flask-app

# ECS
aws ecs describe-tasks --cluster <cluster-name> --tasks <task-id>
# View logs in CloudWatch Logs

# EKS
kubectl logs deployment/flask-app
```

## Troubleshooting

### Container fails to start
```bash
# Check container logs
docker logs flask-app

# Run container interactively for debugging
docker run -it --rm flask-app:latest /bin/bash
```

### Application not accessible
- Verify port mapping: `docker ps` should show `0.0.0.0:5000->5000/tcp`
- Check firewall rules and security groups
- Verify the application is listening on 0.0.0.0 (not 127.0.0.1)

### Permission issues
- The container runs as non-root user `appuser`
- Ensure any mounted volumes have appropriate permissions

## Application Routes

| Route | Method | Description |
|-------|--------|-------------|
| `/` | GET | Home page with HTML template |
| `/about` | GET | About page |
| `/api/hello` | GET | JSON API endpoint returning a hello message |

## Resource Requirements

**Minimum:**
- CPU: 0.25 vCPU
- Memory: 256 MB

**Recommended for Production:**
- CPU: 0.5 vCPU
- Memory: 512 MB

**Scaling Considerations:**
- The application is stateless and can be horizontally scaled
- Use a load balancer for distributing traffic across multiple instances
- Consider using auto-scaling based on CPU/memory metrics

## Support and Maintenance

### Updating the Application
1. Make code changes
2. Rebuild the Docker image with a new tag
3. Push to ECR
4. Update ECS task definition or Kubernetes deployment with new image tag
5. Deploy the update

### Monitoring
- Monitor application logs in CloudWatch Logs (ECS) or CloudWatch Container Insights (EKS)
- Set up CloudWatch alarms for CPU, memory, and HTTP error rates
- Use AWS X-Ray for distributed tracing (requires instrumentation)

## Additional Resources
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
