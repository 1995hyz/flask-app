# Flask Application Docker Guide

This document provides instructions for running the Flask application in a Docker container.

## Docker Build

The Dockerfile is configured to:
- Use Amazon Linux 2023 as the base image
- Install Python 3.9 and pip
- Create a non-root `appuser` for security
- Install Flask dependencies from requirements.txt
- Configure the application to run on port 5000
- Set production-friendly environment variables

## Running the Container

### Basic Usage
```bash
docker run -p 5000:5000 flask-app
```

### With Custom Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Environment Variables

| Variable | Description | Default Value | Required |
|----------|-------------|---------------|----------|
| `FLASK_HOST` | Host interface to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for the application | `5000` | No |
| `FLASK_DEBUG` | Enable/disable debug mode | `False` | No |
| `FLASK_ENV` | Flask environment setting | `production` | No |

## Application Endpoints

Once running, the application provides:
- **`/`** - Home page with HTML template
- **`/about`** - Simple about page  
- **`/api/hello`** - JSON API endpoint

## Health Check

You can verify the application is running by accessing:
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Security Considerations

- The application runs as a non-root user (`appuser`) for enhanced security
- Debug mode is disabled by default in production
- Use environment variables for configuration instead of hardcoded values

## AWS Deployment Recommendations

### Environment Variables
For production deployments on AWS ECS or EKS, manage sensitive environment variables using:
- **ECS**: [AWS Systems Manager Parameter Store or AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS**: [AWS Secrets Manager or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

### Resource Requirements
- **Memory**: 128-256MB minimum
- **CPU**: 0.25 vCPU minimum
- **Storage**: No persistent storage required (stateless application)

## Production Deployment

### Using a Production WSGI Server
For production environments, consider using Gunicorn instead of the Flask development server:

1. **Add Gunicorn to requirements.txt**:
   ```
   gunicorn==21.2.0
   ```

2. **Update Dockerfile CMD**:
   ```dockerfile
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
   ```

3. **Environment Variables for Gunicorn**:
   ```bash
   docker run -p 5000:5000 \
     -e GUNICORN_WORKERS=2 \
     -e GUNICORN_BIND=0.0.0.0:5000 \
     flask-app
   ```

## Troubleshooting

### Container Won't Start
1. Check if port 5000 is already in use: `lsof -i :5000`
2. Verify environment variables are set correctly
3. Check container logs: `docker logs <container_id>`

### Application Not Accessible
1. Ensure port mapping is correct: `-p <host_port>:<container_port>`
2. Verify FLASK_HOST is set to `0.0.0.0` (not `localhost` or `127.0.0.1`)
3. Check firewall/security group settings in cloud environments