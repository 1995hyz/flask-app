# Docker Deployment Guide for Flask Application

## Overview
This Flask application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Docker Image Information
- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: Python 3.9
- **Application Port**: 5000
- **Non-root User**: `appuser`

## Building the Docker Image

To build the Docker image locally:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command
```bash
docker run -p 5000:5000 flask-app
```

### Run with Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  flask-app
```

### Run in Detached Mode
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

## Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode (set to 'true' or 'false') | `false` | No |
| `FLASK_HOST` | Host address for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to listen on | `5000` | No |

**Note**: For production deployments, always set `FLASK_DEBUG=false`.

## Application Endpoints

- **`/`** - Home page with HTML template
- **`/about`** - Simple about page
- **`/api/hello`** - JSON API endpoint

## Testing the Application

Once the container is running, you can test it:

```bash
# Test the home page
curl http://localhost:5000/

# Test the API endpoint
curl http://localhost:5000/api/hello

# Test the about page
curl http://localhost:5000/about
```

## Production Deployment Recommendations

### 1. Use a Production WSGI Server
The Flask development server is not suitable for production. Consider using:

**Option A: Gunicorn (Recommended)**
Update the Dockerfile CMD to:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

Add to requirements.txt:
```
gunicorn==21.2.0
```

**Option B: uWSGI**
Update the Dockerfile CMD to:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

Add to requirements.txt:
```
uWSGI==2.0.23
```

### 2. Security Best Practices

#### Secret Management
For handling sensitive environment variables (API keys, database passwords, etc.):

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **Amazon EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or [KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/enable-kms.html)

#### Container Security
- The container runs as non-root user `appuser` for enhanced security
- Always set `FLASK_DEBUG=false` in production
- Keep base image and dependencies updated regularly

### 3. Health Checks

Add a health check endpoint to your application for container orchestration:

```python
@app.route('/health')
def health():
    return jsonify({'status': 'healthy'}), 200
```

Configure health checks in your container orchestration platform:
- **ECS Task Definition**: Use `healthCheck` parameter
- **Kubernetes**: Use `livenessProbe` and `readinessProbe`

### 4. Logging

The application logs are sent to stdout/stderr and can be viewed using:

```bash
# View logs from running container
docker logs <container-id>

# Follow logs in real-time
docker logs -f <container-id>
```

In AWS:
- **ECS**: Logs are automatically sent to CloudWatch Logs
- **EKS**: Configure CloudWatch Container Insights or use Fluentd/Fluent Bit

## AWS Deployment Options

### Amazon ECS (Elastic Container Service)
1. Push image to Amazon ECR
2. Create ECS task definition with the image
3. Deploy to ECS Fargate or EC2 cluster

### Amazon EKS (Elastic Kubernetes Service)
1. Push image to Amazon ECR
2. Create Kubernetes deployment manifest
3. Deploy to EKS cluster

### AWS App Runner
1. Push image to Amazon ECR
2. Create App Runner service pointing to the image
3. App Runner automatically handles scaling and load balancing

## Troubleshooting

### Container Fails to Start
- Check logs: `docker logs <container-id>`
- Verify port 5000 is not already in use
- Ensure all required files are present in the build context

### Application Not Accessible
- Verify port mapping: `-p 5000:5000`
- Check firewall rules and security groups
- Ensure the application is binding to `0.0.0.0` not `127.0.0.1`

### Permission Issues
- The application runs as `appuser` (non-root)
- Ensure file permissions are correct in the container

## Container Management Commands

```bash
# List running containers
docker ps

# Stop container
docker stop <container-id>

# Remove container
docker rm <container-id>

# View container resource usage
docker stats <container-id>

# Execute command in running container
docker exec -it <container-id> /bin/bash
```

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
