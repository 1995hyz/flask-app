# Docker Instructions for Flask Application

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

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

### Run with Custom Port
You can map the container port to a different host port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

### Run in Interactive Mode (for debugging)
```bash
docker run -it -p 5000:5000 --name flask-app flask-app:latest
```

## Environment Variables

The application currently uses hardcoded values but can be enhanced to support the following environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for the Flask application to listen on | 5000 | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | True | No |

### Example with Environment Variables
```bash
docker run -d -p 5000:5000 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app:latest
```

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

### View Real-time Logs
```bash
docker logs -f flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Start the Container
```bash
docker start flask-app
```

### Remove the Container
```bash
docker rm flask-app
```

### Remove the Image
```bash
docker rmi flask-app:latest
```

## Health Check

To verify the application is running correctly:
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Security Considerations

### Secret Management
For production deployments on AWS, use:
- **Amazon ECS:** [Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **Amazon EKS:** [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secure secret handling

### Production Recommendations
1. **Disable Debug Mode:** Set `FLASK_DEBUG=False` in production
2. **Use a Production WSGI Server:** Replace Flask's built-in server with Gunicorn or uWSGI
3. **Enable HTTPS:** Use a reverse proxy (nginx, ALB) with SSL/TLS certificates
4. **Resource Limits:** Set memory and CPU limits for the container
5. **Non-root User:** The Dockerfile already runs the application as a non-root user (appuser)

## Troubleshooting

### Container Fails to Start
Check the logs for errors:
```bash
docker logs flask-app
```

### Port Already in Use
If port 5000 is already in use, map to a different port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

### Permission Issues
The application runs as a non-root user (appuser). Ensure file permissions are correct if mounting volumes.

## Additional Information

- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Application Port:** 5000
- **User:** appuser (non-root)
- **Working Directory:** /app

## Support

For issues or questions related to the application, please refer to the repository documentation or contact the development team.
