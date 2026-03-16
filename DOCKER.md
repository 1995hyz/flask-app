# Docker Container Documentation

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Application Details
- **Application Type**: Flask Web Application
- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9
- **Default Port**: 5000
- **User**: Non-root user (appuser)

## Building the Docker Image

Build the Docker image from the repository root:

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
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_DEBUG=False \
  flask-app
```

### Run in Detached Mode
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

View logs:
```bash
docker logs flask-app-container
```

Stop the container:
```bash
docker stop flask-app-container
docker rm flask-app-container
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Network interface Flask binds to for incoming connections | `0.0.0.0` | No |
| `FLASK_PORT` | Port number Flask listens on for HTTP requests | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `False` | No |

### Environment Variable Configuration Examples

**Development mode with debug enabled:**
```bash
docker run -p 5000:5000 \
  -e FLASK_DEBUG=True \
  flask-app
```

**Production mode on custom port:**
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Security Recommendations

### Secret Management
For production deployments, use AWS services to manage sensitive environment variables:

- **Amazon ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets at runtime
- **Amazon EKS**: Use [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secret management

**Never hardcode secrets in the Dockerfile or pass them as plain environment variables in production.**

### Production WSGI Server
⚠️ **Important**: The Flask development server is not suitable for production use. For production deployments, use a production-grade WSGI server such as:

- **Gunicorn** (recommended)
- **uWSGI**
- **Waitress**

#### Example: Using Gunicorn

1. Add Gunicorn to `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

2. Update the Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

3. Rebuild and run:
```bash
docker build -t flask-app .
docker run -p 5000:5000 flask-app
```

## Application Routes

The application provides the following endpoints:

- `GET /` - Home page with HTML template
- `GET /about` - About page
- `GET /api/hello` - JSON API endpoint returning a hello message

## Health Check

You can verify the application is running by accessing the API endpoint:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Troubleshooting

### Container fails to start
Check the container logs:
```bash
docker logs <container-id>
```

### Port already in use
If port 5000 is already in use, map to a different host port:
```bash
docker run -p 8080:5000 flask-app
```
Access at: `http://localhost:8080`

### Permission issues
The application runs as a non-root user (`appuser`) for security. If you encounter permission issues with mounted volumes, ensure the host directory has appropriate permissions.

## Container Details

- **Working Directory**: `/app`
- **Exposed Port**: 5000
- **User**: appuser (non-root)
- **Logging**: Application logs are sent to stdout/stderr (viewable with `docker logs`)

## AWS Deployment Considerations

### Amazon ECS
- Use the built image with ECS task definitions
- Configure environment variables in the task definition
- Use Application Load Balancer for traffic distribution
- Enable CloudWatch Logs for centralized logging

### Amazon EKS
- Deploy using Kubernetes manifests or Helm charts
- Use ConfigMaps for non-sensitive configuration
- Use Secrets for sensitive data
- Configure horizontal pod autoscaling based on traffic

### Amazon ECR
Push the image to Amazon Elastic Container Registry:
```bash
# Authenticate to ECR
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com

# Tag the image
docker tag flask-app:latest <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest

# Push to ECR
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/flask-app:latest
```

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Amazon EKS Documentation](https://docs.aws.amazon.com/eks/)
