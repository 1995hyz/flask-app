# Docker Instructions for Flask Application

## Overview
This document provides instructions for building and running the Flask web application in a Docker container.

## Prerequisites
- Docker installed on your system
- Access to the application source code

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables (Optional)
You can customize the application behavior using environment variables:

```bash
docker run -d -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

The following environment variables can be configured (all are optional with defaults):

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Host address for Flask application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask application to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `True` | No |

**Note:** The current implementation uses hardcoded values in `app.py`. To use environment variables, modify the application code to read from `os.environ`.

## Accessing the Application

Once the container is running, access the application at:
- **Home Page:** http://localhost:5000/
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### View Running Containers
```bash
docker ps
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
docker rmi flask-app:latest
```

## Security Considerations

### Secret Management
For production deployments on AWS, use secure secret management:

- **Amazon ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to inject secrets as environment variables in ECS task definitions
- **Amazon EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

**Never hardcode secrets or credentials in the Docker image or environment variables in plain text.**

## Production Considerations

⚠️ **Important:** The Flask development server is not suitable for production use. For production deployments:

1. **Use a Production WSGI Server:** Replace the Flask development server with a production-grade WSGI server such as:
   - **Gunicorn:** `gunicorn -w 4 -b 0.0.0.0:5000 app:app`
   - **uWSGI:** `uwsgi --http 0.0.0.0:5000 --wsgi-file app.py --callable app`

2. **Disable Debug Mode:** Set `FLASK_DEBUG=False` or modify `app.py` to disable debug mode

3. **Use a Reverse Proxy:** Deploy behind a reverse proxy like Nginx or use AWS Application Load Balancer

4. **Enable HTTPS:** Configure SSL/TLS certificates for secure communication

## Troubleshooting

### Container Fails to Start
- Check container logs: `docker logs flask-app`
- Verify port 5000 is not already in use on the host
- Ensure all required files (app.py, templates/) are present in the build context

### Cannot Access Application
- Verify the container is running: `docker ps`
- Check port mapping is correct: `-p 5000:5000`
- Ensure firewall rules allow traffic on port 5000

### Permission Issues
- The application runs as non-root user `appuser` for security
- Ensure file permissions are correct if mounting volumes

## Technical Details

- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9.25
- **Application User:** appuser (non-root)
- **Working Directory:** /app
- **Exposed Port:** 5000
- **Dependencies:** Flask 3.0.0, Werkzeug 3.0.1

## Support

For issues related to:
- **Application code:** Review the application source code and README.md
- **Docker build:** Check the Dockerfile and build logs
- **Container runtime:** Review Docker logs and container configuration
