# Docker Instructions for Flask Application

## Overview
This Flask application has been containerized using Docker. The application runs on port 5000 and includes a simple web interface with API endpoints.

## Prerequisites
- Docker installed on your system
- Port 5000 available on your host machine

## Building the Docker Image

To build the Docker image from the Dockerfile:

```bash
docker build -t flask-app .
```

## Running the Container

To run the containerized Flask application:

```bash
docker run -p 5000:5000 flask-app
```

The application will be accessible at:
- Main page: http://localhost:5000
- About page: http://localhost:5000/about  
- API endpoint: http://localhost:5000/api/hello

## Application Features

- **Web Interface**: Simple HTML template with basic styling
- **API Endpoint**: JSON API at `/api/hello` 
- **Interactive Testing**: Button on main page to test the API
- **Static Content**: About page with basic information

## Container Details

- **Base Image**: Amazon Linux 2023
- **Python Version**: Python 3
- **Application Port**: 5000
- **User**: Non-root user (appuser) for security
- **Environment**: Production mode (debug disabled)

## Stopping the Container

To stop the running container:
1. Find the container ID: `docker ps`
2. Stop the container: `docker stop <container_id>`

## Troubleshooting

If you encounter issues:
1. Ensure port 5000 is not in use by another application
2. Check Docker logs: `docker logs <container_id>`
3. Verify the image was built successfully: `docker images | grep flask-app`

## Security

- Application runs as non-root user (appuser)
- Production environment variables set
- Debug mode disabled for security
- Only necessary files copied to container