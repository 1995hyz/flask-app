# Docker Deployment Guide for Flask Application

## Overview

This Flask web application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Application Details

- **Application Type:** Flask Web Application
- **Python Version:** 3.9
- **Framework:** Flask 3.0.0
- **Port:** 5000 (HTTP)
- **Base Image:** Amazon Linux 2023

## Quick Start

### Build the Docker Image

```bash
docker build -t flask-app .
```

### Run the Container Locally

```bash
docker run -p 5000:5000 flask-app
```

Access the application at: http://localhost:5000

## Environment Variables

The application supports the following optional environment variables for configuration:

| Variable | Description | Required | Default Value |
|----------|-------------|----------|---------------|
| `FLASK_HOST` | Host address for Flask to bind to | No | `0.0.0.0` |
| `FLASK_PORT` | Port number for Flask to listen on | No | `5000` |
| `FLASK_DEBUG` | Enable/disable Flask debug mode (set to 'False' for production) | No | `False` |

### Example with Environment Variables

```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server

The current Dockerfile uses Flask's built-in development server. For production deployments, it's **strongly recommended** to use a production-grade WSGI server.

#### Option A: Gunicorn (Recommended)

Add Gunicorn to `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

Update the Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

#### Option B: uWSGI

Add uWSGI to `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
uWSGI==2.0.23
```

Update the Dockerfile CMD:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### 2. Health Check Configuration

For AWS ECS/EKS deployments, configure health checks:

- **Health Check Path:** `/` or `/api/hello`
- **Health Check Port:** 5000
- **Expected Status Code:** 200
- **Interval:** 30 seconds
- **Timeout:** 5 seconds
- **Healthy Threshold:** 2
- **Unhealthy Threshold:** 3

### 3. Resource Recommendations

**Minimum Resources:**
- CPU: 0.25 vCPU (256 CPU units)
- Memory: 512 MB

**Recommended for Production:**
- CPU: 0.5 vCPU (512 CPU units)
- Memory: 1024 MB

### 4. Logging

The application logs to stdout/stderr, which is automatically captured by Docker and AWS container services. Logs can be viewed through:
- **ECS:** CloudWatch Logs
- **EKS:** CloudWatch Container Insights or your logging solution
- **App Runner:** CloudWatch Logs

## Security Considerations

### Secrets Management

For handling sensitive configuration (API keys, database credentials, etc.):

- **Amazon ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **Amazon EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or Kubernetes Secrets with KMS encryption

Example ECS task definition with Secrets Manager:
```json
{
  "containerDefinitions": [{
    "name": "flask-app",
    "image": "flask-app:latest",
    "secrets": [{
      "name": "API_KEY",
      "valueFrom": "arn:aws:secretsmanager:region:account-id:secret:api-key"
    }]
  }]
}
```

### Security Best Practices

✅ **Implemented:**
- Non-root user (appuser) for running the application
- Debug mode disabled by default
- Minimal base image (Amazon Linux 2023)
- No hardcoded credentials

🔒 **Additional Recommendations:**
- Use AWS WAF for web application firewall protection
- Enable VPC security groups to restrict network access
- Use AWS Certificate Manager for TLS/SSL certificates
- Implement rate limiting for API endpoints
- Regular security scanning of container images

## AWS Deployment Options

### Option 1: Amazon ECS (Elastic Container Service)

1. Push image to Amazon ECR:
```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker tag flask-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
```

2. Create ECS task definition with the image
3. Create ECS service with Application Load Balancer
4. Configure auto-scaling based on CPU/memory metrics

### Option 2: Amazon EKS (Elastic Kubernetes Service)

1. Push image to Amazon ECR (same as above)
2. Create Kubernetes deployment manifest
3. Create Kubernetes service (LoadBalancer or Ingress)
4. Configure Horizontal Pod Autoscaler

### Option 3: AWS App Runner

1. Push image to Amazon ECR
2. Create App Runner service from ECR image
3. Configure auto-scaling and health checks
4. App Runner handles load balancing and TLS automatically

## Application Routes

- **`/`** - Home page with HTML template
- **`/about`** - Simple about page
- **`/api/hello`** - JSON API endpoint returning `{"message": "Hello from Flask API!"}`

## Troubleshooting

### Container Fails to Start

Check logs:
```bash
docker logs <container-id>
```

### Port Already in Use

Change the host port mapping:
```bash
docker run -p 8080:5000 flask-app
```

### Permission Issues

Ensure the application runs as the non-root `appuser` (already configured in Dockerfile).

## File Structure

```
.
├── Dockerfile              # Container build instructions
├── .dockerignore          # Files excluded from Docker build context
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── templates/             # HTML templates
│   └── index.html        # Home page template
└── DOCKER.md             # This documentation file
```

## Support and Resources

- **AWS Transform Documentation:** https://docs.aws.amazon.com/transform/
- **Amazon ECS Documentation:** https://docs.aws.amazon.com/ecs/
- **Amazon EKS Documentation:** https://docs.aws.amazon.com/eks/
- **Flask Documentation:** https://flask.palletsprojects.com/

## Next Steps

1. ✅ Application containerized successfully
2. 📦 Push image to Amazon ECR
3. 🚀 Deploy to AWS container service (ECS/EKS/App Runner)
4. 🔍 Configure monitoring and logging
5. 🔒 Implement secrets management
6. 📊 Set up auto-scaling policies
7. 🌐 Configure custom domain and TLS certificate

---

**Note:** This application is currently using Flask's development server. For production deployments, please implement one of the production WSGI server options mentioned above.
