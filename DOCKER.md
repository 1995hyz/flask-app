# Docker Instructions for Flask Application

## Overview
This document provides instructions for building and running the containerized Flask application.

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

This command:
- Runs the container in detached mode (`-d`)
- Maps port 5000 on the host to port 5000 in the container (`-p 5000:5000`)
- Names the container `flask-app`

### Accessing the Application

Once the container is running, access the application at:
- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

## Environment Variables (Optional)

The application supports the following optional environment variables for configuration:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for Flask application to listen on | 5000 | No |
| `FLASK_DEBUG` | Enable/disable Flask debug mode (should be False in production) | True | No |
| `FLASK_HOST` | Host address for Flask to bind to | 0.0.0.0 | No |

### Example with Environment Variables

```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app:latest
```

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
docker rm -f flask-app
```

## Security Considerations

### Non-Root User
The container runs as a non-root user (`appuser`) for enhanced security.

### Secret Management
For production deployments on AWS, use:
- **Amazon ECS:** [Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for secure environment variable handling
- **Amazon EKS:** [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for Kubernetes secrets

### Production Deployment Recommendations

⚠️ **Important:** The application currently uses Flask's built-in development server, which is not suitable for production use.

For production deployments, consider:

1. **Use a Production WSGI Server:**
   - Gunicorn: `gunicorn -w 4 -b 0.0.0.0:5000 app:app`
   - uWSGI: `uwsgi --http 0.0.0.0:5000 --wsgi-file app.py --callable app`

2. **Disable Debug Mode:**
   - Set `FLASK_DEBUG=False` or modify `app.py` to disable debug mode

3. **Add Health Checks:**
   - Implement a `/health` endpoint for container orchestration platforms

4. **Configure Logging:**
   - Logs are sent to stdout/stderr by default (container-friendly)
   - Consider structured logging for production

## Troubleshooting

### Container Won't Start

Check the logs:
```bash
docker logs flask-app
```

### Port Already in Use

If port 5000 is already in use, map to a different host port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

Then access the application at http://localhost:8080

### Permission Issues

The container runs as `appuser`. Ensure any mounted volumes have appropriate permissions:
```bash
docker run -d -p 5000:5000 -v $(pwd)/data:/app/data --name flask-app flask-app:latest
```

## Image Information

- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9.25
- **Application Port:** 5000
- **Working Directory:** /app
- **User:** appuser (non-root)

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
