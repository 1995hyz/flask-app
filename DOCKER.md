# Docker Instructions for Flask Application

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run
To run the container with default settings:

```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Run with Environment Variables
The application supports the following optional environment variables:

| Environment Variable | Description | Default Value | Required |
|---------------------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (true/false) | `False` | No |

Example with custom configuration:

```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  --name flask-app \
  flask-app
```

## Accessing the Application

Once the container is running, you can access the application at:
- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Remove the Container
```bash
docker rm flask-app
```

### Restart the Container
```bash
docker restart flask-app
```

## Production Deployment Recommendations

### Use a Production WSGI Server
The Flask built-in development server is not suitable for production. Consider using:
- **Gunicorn**: A Python WSGI HTTP server
- **uWSGI**: Another popular WSGI server

Example Dockerfile modification for Gunicorn:

1. Add Gunicorn to `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

2. Update the CMD in Dockerfile:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

### Security Best Practices

#### Secret Management
For production deployments on AWS, use:
- **Amazon ECS**: Integrate with [AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **Amazon EKS**: Use [Kubernetes Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) with AWS Secrets Manager or KMS encryption

Never hardcode secrets in the Dockerfile or pass them as plain environment variables in production.

#### Disable Debug Mode
Always ensure `FLASK_DEBUG=false` in production environments to prevent security vulnerabilities.

## Health Check

You can add a health check to your Docker run command:

```bash
docker run -d \
  -p 5000:5000 \
  --name flask-app \
  --health-cmd="curl -f http://localhost:5000/ || exit 1" \
  --health-interval=30s \
  --health-timeout=10s \
  --health-retries=3 \
  flask-app
```

## Troubleshooting

### Container Won't Start
1. Check container logs: `docker logs flask-app`
2. Verify port 5000 is not already in use: `netstat -an | grep 5000`
3. Ensure all required files are present in the build context

### Application Not Accessible
1. Verify the container is running: `docker ps`
2. Check port mapping is correct: `docker port flask-app`
3. Ensure firewall rules allow traffic on the specified port

### Permission Issues
The application runs as a non-root user (`appuser`) for security. If you encounter permission issues with mounted volumes, ensure the volume permissions are set correctly.

## Additional Resources
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/intro.html)
