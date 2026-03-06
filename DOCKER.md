# Docker Documentation for Flask Application

## Overview
This document provides instructions for building, running, and deploying the containerized Flask application.

## Image Details
- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9
- **Application Port:** 5000
- **User:** appuser (non-root)

## Building the Docker Image

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run
```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables (Optional)
```bash
docker run -d -p 5000:5000 \
  --name flask-app \
  flask-app:latest
```

### Access the Application
- **Home Page:** http://localhost:5000
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

## Environment Variables

The following environment variables can be configured (all are optional):

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| FLASK_PORT | Port number for the Flask application to listen on | 5000 | No |
| FLASK_DEBUG | Enable or disable Flask debug mode (should be False in production) | True (in code) | No |
| FLASK_HOST | Host address for Flask to bind to | 0.0.0.0 | No |

**Note:** The current implementation has hardcoded values in `app.py`. For production deployments, consider modifying the application code to read these values from environment variables.

## Secret Management

For production deployments on AWS:
- **Amazon ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **Amazon EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secret management

## Container Management

### View Logs
```bash
docker logs flask-app
```

### Stop Container
```bash
docker stop flask-app
```

### Remove Container
```bash
docker rm flask-app
```

### Remove Image
```bash
docker rmi flask-app:latest
```

## Health Check

Test the application is running:
```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Exposed Ports
- **5000:** Flask application HTTP port

## Application Routes
- `/` - Home page with HTML template
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint

## Security Considerations
- The container runs as a non-root user (`appuser`) for enhanced security
- Debug mode is currently enabled in the source code - consider disabling for production
- No sensitive data or credentials are stored in the image
- Logs are sent to stdout/stderr for container-native logging

## Deployment to AWS

### Amazon ECS
1. Push the image to Amazon ECR
2. Create an ECS task definition referencing the image
3. Configure the container port mapping (5000)
4. Deploy as an ECS service with appropriate security groups

### Amazon EKS
1. Push the image to Amazon ECR
2. Create a Kubernetes deployment manifest
3. Expose the service using a LoadBalancer or Ingress
4. Configure health checks and resource limits

## Troubleshooting

### Container won't start
- Check logs: `docker logs flask-app`
- Verify port 5000 is not already in use
- Ensure sufficient system resources

### Application not accessible
- Verify port mapping: `docker ps`
- Check firewall rules
- Ensure the container is running: `docker ps -a`

### Dependencies issues
- Rebuild the image: `docker build --no-cache -t flask-app:latest .`
- Verify requirements.txt is present and correct

## Additional Notes
- The application is stateless and does not require persistent storage
- Logging is configured to output to stdout/stderr for container compatibility
- The .dockerignore file excludes unnecessary files from the build context
