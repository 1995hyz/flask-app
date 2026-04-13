# Docker Deployment Guide for Flask Application

## Overview
This Flask web application has been successfully containerized using Docker. The application serves HTML templates and provides JSON API endpoints.

## Container Image
- **Image Name:** `flask-app`
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9
- **Application Port:** 5000

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Access the Application
- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

### View Logs
```bash
docker logs flask-app
```

### Stop the Container
```bash
docker stop flask-app
docker rm flask-app
```

## Environment Variables

The application supports the following environment variables for configuration:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode (true/false). **Set to False in production.** | `False` | No |
| `FLASK_PORT` | Port number for the Flask application to listen on | `5000` | No |
| `FLASK_HOST` | Host address for Flask application to bind to | `0.0.0.0` | No |

### Example with Environment Variables
```bash
docker run -d \
  -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app
```

## Production Deployment Considerations

### ⚠️ Important: Production WSGI Server Required
The Flask built-in development server is **NOT suitable for production use**. For production deployments, you should use a production-grade WSGI server such as:

- **Gunicorn** (Recommended for most use cases)
- **uWSGI**
- **Waitress**

#### Example: Adding Gunicorn to Production Deployment

1. **Update requirements.txt:**
```
Flask==3.0.0
Werkzeug==3.0.1
gunicorn==21.2.0
```

2. **Update Dockerfile CMD:**
```dockerfile
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
```

3. **Rebuild and run:**
```bash
docker build -t flask-app .
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Security Best Practices
- ✅ Application runs as non-root user (`appuser`)
- ✅ Debug mode disabled by default
- ✅ No hardcoded secrets in the image
- ⚠️ Always set `FLASK_DEBUG=False` in production environments

### AWS ECS/EKS Deployment

#### Environment Variables in ECS Task Definition
```json
{
  "environment": [
    {
      "name": "FLASK_DEBUG",
      "value": "False"
    },
    {
      "name": "FLASK_PORT",
      "value": "5000"
    }
  ]
}
```

#### Port Mapping
- **Container Port:** 5000
- **Protocol:** TCP
- **Health Check Path:** `/` or `/api/hello`

#### Resource Recommendations
- **CPU:** 256-512 (0.25-0.5 vCPU)
- **Memory:** 512-1024 MB
- **Health Check:** HTTP GET to `/` (expected status: 200)

### Health Check Configuration

#### Docker Health Check
Add to Dockerfile:
```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:5000/ || exit 1
```

#### ECS Health Check
```json
{
  "healthCheck": {
    "command": ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"],
    "interval": 30,
    "timeout": 5,
    "retries": 3,
    "startPeriod": 10
  }
}
```

## Application Routes

| Route | Method | Description | Response Type |
|-------|--------|-------------|---------------|
| `/` | GET | Home page with HTML template | HTML |
| `/about` | GET | About page | HTML |
| `/api/hello` | GET | JSON API endpoint | JSON |

## Troubleshooting

### Container Won't Start
```bash
# Check container logs
docker logs flask-app

# Run container in interactive mode
docker run -it --rm -p 5000:5000 flask-app
```

### Port Already in Use
```bash
# Use a different host port
docker run -d -p 8080:5000 --name flask-app flask-app
```

### Permission Issues
The application runs as the `appuser` user (non-root). Ensure any mounted volumes have appropriate permissions:
```bash
docker run -d \
  -p 5000:5000 \
  -v $(pwd)/data:/app/data:rw \
  --name flask-app \
  flask-app

# Fix permissions if needed
chmod -R 755 ./data
```

## Container Details

### Image Layers
1. Amazon Linux 2023 base image
2. Python 3.9 and pip installation
3. Non-root user creation (`appuser`)
4. Application code and dependencies
5. Environment configuration

### Exposed Ports
- **5000/tcp** - Flask application HTTP port

### Working Directory
- `/app` - Application root directory

### User
- `appuser` (non-root) - Application runs with minimal privileges

## Development Workflow

### Local Development with Docker
```bash
# Build the image
docker build -t flask-app .

# Run with debug mode enabled
docker run -d \
  -p 5000:5000 \
  -e FLASK_DEBUG=True \
  --name flask-app-dev \
  flask-app

# View real-time logs
docker logs -f flask-app-dev
```

### Rebuilding After Code Changes
```bash
# Stop and remove existing container
docker stop flask-app && docker rm flask-app

# Rebuild image
docker build -t flask-app .

# Start new container
docker run -d -p 5000:5000 --name flask-app flask-app
```

## Additional Resources

- **Flask Documentation:** https://flask.palletsprojects.com/
- **Docker Documentation:** https://docs.docker.com/
- **AWS ECS Documentation:** https://docs.aws.amazon.com/ecs/
- **AWS EKS Documentation:** https://docs.aws.amazon.com/eks/

## Support

For issues related to:
- **Application code:** Review application logs with `docker logs flask-app`
- **Container runtime:** Check Docker daemon logs
- **AWS deployment:** Consult AWS CloudWatch logs and ECS/EKS service events
