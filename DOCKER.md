# Docker Deployment Guide for Flask Application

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

### Basic Run Command
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Run with Custom Configuration
You can override the default configuration using environment variables:

```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host address for Flask to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for Flask to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `False` | No |

### Secret Management
This application does not require any secrets or credentials. If you add database connections or API keys in the future, use:
- **Amazon ECS**: [Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **Amazon EKS**: [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### Follow Container Logs (real-time)
```bash
docker logs -f flask-app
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

## Accessing the Application

Once the container is running, you can access the application at:

- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

If you changed the port using the `-p` flag, adjust the URL accordingly.

## Health Check

You can verify the application is running by making a request to any endpoint:

```bash
curl http://localhost:5000/
```

Or test the API endpoint:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Deployment Recommendations

### Use a Production WSGI Server
The current Dockerfile uses Flask's built-in development server. For production deployments, consider using a production-grade WSGI server:

#### Option 1: Gunicorn (Recommended)
Add to `requirements.txt`:
```
gunicorn==21.2.0
```

Update the Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

#### Option 2: uWSGI
Add to `requirements.txt`:
```
uWSGI==2.0.23
```

Update the Dockerfile CMD:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### Security Best Practices
- ✅ Container runs as non-root user (`appuser`)
- ✅ Debug mode is disabled by default
- ✅ No hardcoded secrets in the image
- ⚠️ Always set `FLASK_DEBUG=False` in production
- ⚠️ Use HTTPS/TLS termination at the load balancer level
- ⚠️ Implement rate limiting for API endpoints
- ⚠️ Keep dependencies updated regularly

### Resource Limits
When deploying to production, set appropriate resource limits:

```bash
docker run -d \
  -p 5000:5000 \
  --memory="512m" \
  --cpus="1.0" \
  --name flask-app \
  flask-app
```

## Troubleshooting

### Container Fails to Start
1. Check container logs: `docker logs flask-app`
2. Verify port 5000 is not already in use: `netstat -an | grep 5000`
3. Ensure all required files are present in the build context

### Application Not Accessible
1. Verify the container is running: `docker ps`
2. Check port mapping: `docker port flask-app`
3. Test from inside the container: `docker exec flask-app curl http://localhost:5000`

### Permission Issues
The container runs as user `appuser` (non-root). If you encounter permission issues:
1. Verify file ownership in the image
2. Check that no files are being written to read-only locations

## Image Information

- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Application User**: `appuser` (non-root)
- **Working Directory**: `/app`
- **Exposed Port**: 5000

## Support and Documentation

For more information about the application, see the main [README.md](README.md) file.

For Flask documentation, visit: https://flask.palletsprojects.com/
