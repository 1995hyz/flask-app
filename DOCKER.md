# Docker Container Documentation

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Application Details
- **Application Type:** Python Flask Web Application
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Exposed Port:** 5000

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Run with Environment Variables
```bash
docker run -d -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `False` | No |

## Accessing the Application

Once the container is running, you can access the application at:
- **Home Page:** http://localhost:5000/
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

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

### Remove the Image
```bash
docker rmi flask-app
```

## Security Considerations

### Secret Management
For production deployments, it is recommended to use AWS services for managing secrets and sensitive environment variables:

- **Amazon ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets into your containers
- **Amazon EKS:** Use [Kubernetes Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) with AWS Secrets Manager or KMS encryption

### Non-Root User
The container runs as a non-root user (`appuser`) for enhanced security.

## Production Deployment Notes

⚠️ **Important:** The Flask built-in development server is not suitable for production use. For production deployments, consider:

1. **Using a Production WSGI Server:** Deploy with Gunicorn or uWSGI
   ```bash
   # Example with Gunicorn (add to requirements.txt and update CMD in Dockerfile)
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
   ```

2. **Disable Debug Mode:** Always set `FLASK_DEBUG=False` in production

3. **Use a Reverse Proxy:** Deploy behind Nginx or AWS Application Load Balancer

4. **Enable HTTPS:** Use SSL/TLS certificates for secure communication

## Troubleshooting

### Container Won't Start
- Check logs: `docker logs flask-app`
- Verify port 5000 is not already in use: `netstat -an | grep 5000`

### Cannot Access Application
- Ensure port mapping is correct: `-p 5000:5000`
- Check firewall rules allow traffic on port 5000
- Verify container is running: `docker ps`

### Permission Issues
- The application runs as `appuser` (non-root)
- Ensure all application files have correct ownership

## Additional Resources
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS Container Services](https://aws.amazon.com/containers/)
