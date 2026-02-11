# Docker Documentation for Flask Application

## Overview

This documentation provides instructions for running the containerized Flask application that was built from the Dockerfile.

## Application Details

- **Application Type**: Flask Web Application
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version**: 3.9.25
- **Framework**: Flask 3.0.0
- **Default Port**: 5000

## Running the Container

### Basic Run Command
```bash
docker run -p 5000:5000 flask-app
```

### Run with Environment Variables (Optional)
```bash
docker run -p 5000:5000 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=false \
  flask-app
```

### Run in Detached Mode
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

## Available Environment Variables

| Variable Name | Description | Required | Default Value |
|---------------|-------------|----------|---------------|
| `FLASK_PORT` | Port number for Flask application to listen on | No | 5000 |
| `FLASK_DEBUG` | Enable/disable Flask debug mode for development | No | true (in current code) |

**Note**: Environment variables are currently not implemented in the application code but can be added for production deployments.

## Application Endpoints

Once the container is running, you can access:

- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about  
- **API Endpoint**: http://localhost:5000/api/hello

## Container Details

- **User**: Runs as non-root user `appuser` for security
- **Working Directory**: `/app`
- **Exposed Port**: 5000
- **Process**: Python Flask development server

## Building the Image

If you need to rebuild the image:

```bash
docker build -t flask-app .
```

## Production Considerations

For production deployments:

1. **Environment Variables**: Consider implementing environment variable support for configuration
2. **Production Server**: Replace the Flask development server with a production WSGI server like Gunicorn
3. **Debug Mode**: Ensure debug mode is disabled in production
4. **Logging**: Configure proper logging for container environments
5. **Health Checks**: Add health check endpoints for orchestration platforms

## Troubleshooting

### Container Fails to Start
- Check container logs: `docker logs flask-app-container`
- Verify port is not already in use: `lsof -i :5000`

### Cannot Access Application
- Ensure port mapping is correct: `-p 5000:5000`
- Check if container is running: `docker ps`
- Verify firewall settings allow traffic on port 5000

## Container Management

### View Running Containers
```bash
docker ps
```

### Stop Container
```bash
docker stop flask-app-container
```

### Remove Container
```bash
docker rm flask-app-container
```

### View Container Logs
```bash
docker logs flask-app-container
```