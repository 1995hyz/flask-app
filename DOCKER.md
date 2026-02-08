# Flask Application Docker Deployment Guide

## Overview
This is a containerized Flask web application with HTML templates and API endpoints.

## Quick Start
```bash
# Build the Docker image
docker build -t flask-app .

# Run the container
docker run -p 5000:5000 flask-app
```

The application will be available at `http://localhost:5000`

## Environment Variables

The following environment variables can be configured:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for the Flask application to listen on | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | `False` | No |
| `FLASK_HOST` | Host interface for the Flask application to bind to | `0.0.0.0` | No |

## Production Deployment
```bash
# Run with custom port and production settings
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Health Check
The container includes a health check that verifies the application is responding on port 5000. The health check runs every 30 seconds.

## Application Features

### Routes
- `/` - Home page with HTML template and API test functionality
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint that returns a greeting message

### Technical Details
- **Base Image**: Amazon Linux 2023
- **Python Version**: 3.9
- **Framework**: Flask 3.0.0
- **Port**: 5000 (configurable)
- **User**: Runs as non-root user `appuser`

## Security Features
- Runs as non-root user
- Production environment settings
- Minimal base image with only necessary dependencies
- Health check for container monitoring

## Troubleshooting

### Check container logs
```bash
docker logs <container_id>
```

### Test the API endpoint
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

### Access the application
Open your browser and navigate to `http://localhost:5000` to see the home page with interactive API testing.