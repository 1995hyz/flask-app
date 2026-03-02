# Flask Application - Docker Guide

## Overview

This Flask application has been containerized using Docker with Amazon Linux 2023 as the base image. The application serves both web pages and API endpoints on port 5000.

## Building the Image

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Usage
```bash
docker run -p 5000:5000 flask-app
```

### With Environment Variables
```bash
docker run -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  flask-app
```

### Running in Background
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Server host binding address | `0.0.0.0` | No |
| `FLASK_PORT` | Server port number | `5000` | No |
| `FLASK_DEBUG` | Enable debug mode for development | `False` | No |

## Available Endpoints

Once running, the application provides these endpoints:

- **Home Page**: `http://localhost:5000/` - Main page with HTML template
- **API Endpoint**: `http://localhost:5000/api/hello` - JSON API that returns a hello message
- **About Page**: `http://localhost:5000/about` - Simple about page with static HTML

## Testing the Application

After starting the container, you can test the endpoints:

```bash
# Test the home page
curl http://localhost:5000/

# Test the API endpoint
curl http://localhost:5000/api/hello

# Test the about page
curl http://localhost:5000/about
```

## Production Considerations

### Security
- The application runs as a non-root user (`appuser`) for security
- For production deployments, consider using a production WSGI server like Gunicorn instead of Flask's development server

### Secret Management
For handling sensitive environment variables in AWS:
- **ECS**: Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) 
- **EKS**: Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

### Scaling
- The application is stateless and can be horizontally scaled
- No persistent storage requirements - all data is served from memory

## Container Management

### View logs
```bash
docker logs flask-app-container
```

### Stop the container
```bash
docker stop flask-app-container
```

### Remove the container
```bash
docker rm flask-app-container
```

## Troubleshooting

### Container fails to start
- Check if port 5000 is already in use: `netstat -tulpn | grep 5000`
- Verify environment variables are correctly set
- Check container logs: `docker logs <container-id>`

### Application not accessible
- Ensure port mapping is correct: `-p 5000:5000`
- Verify firewall settings allow traffic on port 5000
- Check that the application is binding to `0.0.0.0` (not just `127.0.0.1`)