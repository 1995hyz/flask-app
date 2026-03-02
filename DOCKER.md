# Flask Application - Docker Deployment Guide

## Overview
This Flask web application has been containerized and is ready for deployment. The application provides basic web pages and API endpoints.

## Application Details
- **Base Image**: Amazon Linux 2023
- **Runtime**: Python 3.9
- **Framework**: Flask 3.0.0
- **Port**: 5000 (configurable via environment variables)
- **User**: Non-root user (appuser)

## Environment Variables

The following environment variables can be configured:

### Required Environment Variables
None - the application will run with defaults.

### Optional Environment Variables
| Variable | Description | Default Value | Example |
|----------|-------------|---------------|---------|
| `FLASK_HOST` | Application bind host address | `0.0.0.0` | `0.0.0.0` |
| `FLASK_PORT` | Application port number | `5000` | `8080` |
| `FLASK_DEBUG` | Enable/disable Flask debug mode | `false` | `true` |

## Running the Container

### Basic Run Command
```bash
docker run -p 5000:5000 flask-app:latest
```

### With Custom Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app:latest
```

### For Production Deployment
```bash
docker run -d \
  --name flask-app \
  -p 5000:5000 \
  --restart unless-stopped \
  -e FLASK_DEBUG=false \
  flask-app:latest
```

## Application Endpoints

Once running, the application provides:

- **`/`** - Home page with HTML template
- **`/about`** - Simple about page
- **`/api/hello`** - JSON API endpoint returning welcome message

## Health Check

You can verify the application is running by:

```bash
# Test the main page
curl http://localhost:5000/

# Test the API endpoint
curl http://localhost:5000/api/hello
```

Expected API response:
```json
{"message": "Hello from Flask API!"}
```

## Security Considerations

### Secret Management
- No secrets are currently required by this application
- For production deployments with secrets, use:
  - **ECS**: [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
  - **EKS**: [Secrets Manager or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

### Container Security
- Runs as non-root user (`appuser`)
- No privileged access required
- Minimal base image with only necessary dependencies

## Troubleshooting

### Container Won't Start
1. Check if port 5000 is available: `netstat -an | grep 5000`
2. Verify environment variables are correctly set
3. Check container logs: `docker logs <container-id>`

### Application Not Accessible
1. Ensure port mapping is correct in docker run command
2. Verify firewall/security group settings allow traffic on the specified port
3. Check if application is binding to correct interface (0.0.0.0 vs localhost)

### Performance Considerations
- This uses Flask's development server - for production use a WSGI server like Gunicorn
- Consider implementing health checks for orchestrated deployments
- Monitor resource usage and scale accordingly

## Build Information
- **Build Context**: Repository root directory
- **Dockerfile Location**: `./Dockerfile`
- **Python Dependencies**: Managed via `requirements.txt`