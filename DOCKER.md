# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been containerized using Docker with Amazon Linux 2023 as the base image. The application runs as a non-root user (appuser) for enhanced security.

## Prerequisites
- Docker installed on your system
- Port 5000 available (or configure a different port using environment variables)

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

Access the application at: `http://localhost:5000`

## Environment Variables

The application supports the following environment variables for configuration:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for the Flask application | `5000` | No |
| `FLASK_HOST` | Host address to bind the application | `0.0.0.0` | No |
| `FLASK_DEBUG` | Enable Flask debug mode (set to 'true' for development) | `False` | No |

### Running with Custom Configuration
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app
```

## Application Routes

- **`/`** - Home page with HTML template
- **`/about`** - Simple about page
- **`/api/hello`** - JSON API endpoint

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The current setup uses Flask's built-in development server. For production, use a WSGI server like Gunicorn or uWSGI.

#### Example with Gunicorn:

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

### 2. Security Best Practices

#### Secret Management
For production deployments on AWS, use:
- **Amazon ECS**: [Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for sensitive environment variables
- **Amazon EKS**: [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

⚠️ **Never hardcode secrets in the Dockerfile or pass them as plain environment variables in production.**

#### Additional Security Measures
- Always set `FLASK_DEBUG=false` in production
- Use HTTPS/TLS termination at the load balancer level
- Implement rate limiting and request validation
- Keep dependencies updated regularly

### 3. Health Checks

Add a health check endpoint to your application:

```python
@app.route('/health')
def health():
    return jsonify({'status': 'healthy'}), 200
```

Configure Docker health check in your deployment:
```bash
docker run -d \
  -p 5000:5000 \
  --health-cmd="curl -f http://localhost:5000/health || exit 1" \
  --health-interval=30s \
  --health-timeout=10s \
  --health-retries=3 \
  --name flask-app \
  flask-app
```

### 4. Logging
The application logs to stdout/stderr by default, which is container-friendly. Logs can be viewed using:
```bash
docker logs flask-app
```

For production, integrate with centralized logging solutions like:
- AWS CloudWatch Logs
- ELK Stack (Elasticsearch, Logstash, Kibana)
- Datadog, Splunk, or similar

## Container Management

### View Logs
```bash
docker logs flask-app
docker logs -f flask-app  # Follow logs in real-time
```

### Stop the Container
```bash
docker stop flask-app
```

### Remove the Container
```bash
docker rm flask-app
```

### Access Container Shell (for debugging)
```bash
docker exec -it flask-app /bin/bash
```

## Troubleshooting

### Container Won't Start
1. Check logs: `docker logs flask-app`
2. Verify port availability: `netstat -an | grep 5000`
3. Ensure all required files are present in the build context

### Application Not Accessible
1. Verify container is running: `docker ps`
2. Check port mapping: `docker port flask-app`
3. Test from within container: `docker exec flask-app curl http://localhost:5000`

### Permission Issues
The application runs as the `appuser` non-root user. If you need to modify files or install packages, you may need to switch to root temporarily during debugging.

## AWS Deployment

### Amazon ECS
Deploy this container to ECS using:
- Task definitions with the built image
- Application Load Balancer for traffic distribution
- Auto Scaling for high availability
- CloudWatch for monitoring and logging

### Amazon EKS
Deploy to Kubernetes using:
- Deployment manifests
- Service for load balancing
- Ingress for external access
- Horizontal Pod Autoscaler for scaling

## Image Information

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **User**: appuser (non-root)
- **Working Directory**: `/app`
- **Exposed Port**: 5000

## Support and Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
