# Docker Instructions for Flask Application

## Overview
This document provides instructions for building and running the Flask application in a Docker container.

## Application Details
- **Application Type:** Python Flask Web Application
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Default Port:** 5000
- **User:** Non-root user (appuser)

## Prerequisites
- Docker installed and running
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Custom Port Mapping

```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

This maps the container's port 5000 to the host's port 8080.

## Environment Variables

The application currently uses hardcoded configuration values. For production deployments, consider the following optional environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `PORT` | Port number for Flask application | 5000 | No |
| `FLASK_DEBUG` | Enable/disable Flask debug mode | True (in code) | No |
| `FLASK_HOST` | Host address for Flask to bind to | 0.0.0.0 | No |

**Note:** The current implementation does not read these environment variables. To use them, modify `app.py` to read from environment variables using `os.environ.get()`.

### Example with Environment Variables (requires code modification)

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=false \
  -e PORT=5000 \
  --name flask-app \
  flask-app:latest
```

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

## Health Check

Test if the application is running:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Considerations

### Debug Mode
⚠️ **Important:** The application currently runs with `debug=True` in the source code. For production deployments:
- Set `debug=False` in `app.py`
- Or modify the code to read from environment variable: `app.run(debug=os.environ.get('FLASK_DEBUG', 'false').lower() == 'true')`

### Production WSGI Server
The Flask development server is not suitable for production. Consider using a production-grade WSGI server:

#### Option 1: Gunicorn
Add to `requirements.txt`:
```
gunicorn==21.2.0
```

Update Dockerfile CMD:
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

#### Option 2: uWSGI
Add to `requirements.txt`:
```
uwsgi==2.0.23
```

Update Dockerfile CMD:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

## AWS ECS/EKS Deployment

### Secret Management
For handling sensitive environment variables in AWS:
- **ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS:** Use [Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

### Container Logging
The application logs to stdout/stderr, which is compatible with:
- AWS CloudWatch Logs (ECS/EKS)
- Docker logs command
- Container orchestration platforms

## Troubleshooting

### Container Won't Start
Check logs for errors:
```bash
docker logs flask-app
```

### Port Already in Use
If port 5000 is already in use, map to a different host port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app:latest
```

### Permission Issues
The container runs as a non-root user (appuser) for security. If you encounter permission issues with mounted volumes, ensure proper ownership:
```bash
chown -R 1000:1000 /path/to/volume
```

## Security Notes

- Container runs as non-root user (appuser) for enhanced security
- No sensitive credentials are stored in the image
- Application does not require external database or services
- All dependencies are pinned to specific versions in requirements.txt

## Image Information

- **Image Size:** Optimized with multi-layer caching
- **Base OS:** Amazon Linux 2023
- **Security Updates:** Base image includes latest security patches
- **Build Context:** Optimized with .dockerignore file

## Support

For issues or questions:
1. Check container logs: `docker logs flask-app`
2. Verify port availability: `netstat -an | grep 5000`
3. Test connectivity: `curl http://localhost:5000/api/hello`
