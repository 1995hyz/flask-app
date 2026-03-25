# Docker Deployment Guide for Flask Application

## Overview
This Flask application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Container Image
- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: Non-root user (appuser)

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container Locally
```bash
docker run -p 5000:5000 flask-app
```

Access the application at: `http://localhost:5000`

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Required | Default | Secret |
|----------|-------------|----------|---------|--------|
| `FLASK_PORT` | Port number for the Flask application to listen on | No | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (set to 'False' for production) | No | `False` | No |
| `FLASK_HOST` | Host address for the Flask application to bind to | No | `0.0.0.0` | No |

### Example with Custom Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The current setup uses Flask's built-in development server. For production deployments, it's **strongly recommended** to use a production-grade WSGI server like Gunicorn or uWSGI.

#### Option A: Using Gunicorn (Recommended)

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

**Run with Gunicorn:**
```bash
docker run -p 5000:5000 flask-app
```

#### Option B: Using uWSGI

**Update requirements.txt:**
```
Flask==3.0.0
Werkzeug==3.0.1
uwsgi==2.0.23
```

**Update Dockerfile CMD:**
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### 2. Security Best Practices

#### Secret Management
For production deployments on AWS:
- **ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/enable-kms.html) for secret management

#### Additional Security Measures
- Always set `FLASK_DEBUG=False` in production
- Keep dependencies updated regularly
- Use specific version tags for the base image instead of `latest`
- Implement proper logging and monitoring
- Use HTTPS/TLS termination at the load balancer level

### 3. Health Checks

For container orchestration platforms, consider adding a health check endpoint:

**Add to app.py:**
```python
@app.route('/health')
def health():
    return jsonify({'status': 'healthy'}), 200
```

**Docker health check:**
```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/health || exit 1
```

### 4. Logging Configuration

The application logs are sent to stdout/stderr, which is compatible with:
- Docker logs: `docker logs <container-id>`
- AWS CloudWatch Logs (when configured with ECS/EKS)
- AWS App Runner logs

## AWS Deployment Options

### Amazon ECS (Elastic Container Service)
1. Push the image to Amazon ECR
2. Create an ECS task definition with the container image
3. Configure environment variables in the task definition
4. Deploy to ECS Fargate or EC2

### Amazon EKS (Elastic Kubernetes Service)
1. Push the image to Amazon ECR
2. Create Kubernetes deployment and service manifests
3. Use ConfigMaps for environment variables
4. Use Secrets for sensitive data

### AWS App Runner
1. Push the image to Amazon ECR
2. Create an App Runner service
3. Configure port 5000 and environment variables
4. App Runner handles auto-scaling and load balancing

## Application Routes

- `/` - Home page with HTML template
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint

## Troubleshooting

### Container fails to start
- Check logs: `docker logs <container-id>`
- Verify port 5000 is not already in use
- Ensure environment variables are correctly set

### Application not accessible
- Verify port mapping: `-p 5000:5000`
- Check firewall rules and security groups
- Ensure the container is running: `docker ps`

### Performance issues
- Increase worker processes for Gunicorn/uWSGI
- Monitor container resource usage
- Consider horizontal scaling with multiple containers

## Support and Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
