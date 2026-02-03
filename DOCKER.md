# Docker Instructions for Flask Application

## Overview
This Flask application has been successfully containerized and is ready to run in Docker.

## Build the Docker Image
```bash
docker build -t flask-app .
```

## Run the Container

### Basic Run
```bash
docker run -p 5000:5000 flask-app
```

### Run in Background (Detached Mode)
```bash
docker run -d -p 5000:5000 --name my-flask-app flask-app
```

### Run with Custom Port Mapping
```bash
docker run -p 8080:5000 flask-app
```
*Access the application at http://localhost:8080*

## Access the Application

Once the container is running, you can access:

- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about  
- **API Endpoint:** http://localhost:5000/api/hello

## Container Management

### View Running Containers
```bash
docker ps
```

### Stop the Container
```bash
docker stop my-flask-app
```

### Remove the Container
```bash
docker rm my-flask-app
```

### View Container Logs
```bash
docker logs my-flask-app
```

## Application Features
- **Framework:** Flask 3.0.0
- **Port:** 5000 (configurable via port mapping)
- **Routes:**
  - `/` - Home page with interactive API test button
  - `/about` - Simple about page
  - `/api/hello` - JSON API endpoint
- **Security:** Runs as non-root user (`appuser`)
- **Base Image:** Amazon Linux 2023 with Python 3

## Troubleshooting

If the container fails to start, check the logs:
```bash
docker logs <container-name>
```

Common issues:
- Port already in use: Change the host port mapping (e.g., `-p 8080:5000`)
- Permission issues: The container runs as `appuser` for security

## Production Deployment

For production use, consider:
- Using environment variables for configuration
- Adding health checks
- Setting up proper logging
- Using container orchestration (Kubernetes, ECS, etc.)
- Implementing proper secret management