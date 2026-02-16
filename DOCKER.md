# Docker Instructions for Flask Application

## Overview
This Flask application has been successfully containerized and is ready for deployment.

## Image Details
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Application Port**: 5000
- **User**: appuser (non-root for security)
- **Application Directory**: /app

## Building the Image
```bash
docker build -t flask-app .
```

## Running the Container
```bash
# Run in foreground
docker run -p 5000:5000 flask-app

# Run in background (detached mode)
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

## Accessing the Application
Once the container is running, access the application at:
- **Home Page**: http://localhost:5000
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Application Routes
- `/` - Home page with interactive HTML template
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint returning a greeting message

## Environment Variables
This application does not require any environment variables for basic operation.

## Security Features
- Runs as non-root user (`appuser`)
- Uses minimal Amazon Linux base image
- Only exposes necessary port (5000)

## Production Deployment Recommendations

### For AWS ECS
- Use the built Docker image with ECS task definitions
- Configure health checks on port 5000
- Consider using ALB for load balancing
- For secrets, use [ECS with AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)

### For AWS EKS
- Deploy using Kubernetes manifests
- Configure appropriate resource limits
- Set up ingress controllers for external access
- For secrets, use [EKS with AWS Secrets Manager or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

### Production WSGI Server
The container currently uses Flask's development server. For production, consider:
- Adding Gunicorn or uWSGI to requirements.txt
- Modifying the CMD to use a production WSGI server
- Example: `CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]`

## Health Check
The application serves on all interfaces (0.0.0.0:5000) and can be health checked at any of its endpoints.

## Logs
Application logs are sent to stdout and can be viewed with:
```bash
docker logs <container_id>
```