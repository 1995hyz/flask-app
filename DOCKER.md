# Docker Deployment Guide

This document provides instructions for running the containerized Flask application.

## Quick Start

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -p 5000:5000 flask-app
```

Access the application at: http://localhost:5000

## Configuration

The application supports the following environment variables:

### Optional Environment Variables
- `FLASK_HOST`: Host interface to bind Flask server to (default: "0.0.0.0")
- `FLASK_PORT`: Port number for Flask server to listen on (default: "5000") 
- `FLASK_DEBUG`: Enable Flask debug mode (default: "false")

### Example with Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Application Routes

- `/` - Home page with HTML template and JavaScript API test
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint returning a hello message

## Production Deployment

### AWS ECS Deployment
For production deployment on AWS ECS:

1. **Push to ECR**: Push the Docker image to Amazon Elastic Container Registry
2. **Task Definition**: Create an ECS task definition with appropriate resource limits
3. **Service Configuration**: Configure the ECS service with desired number of instances
4. **Load Balancer**: Use Application Load Balancer for high availability

### Environment Variables in ECS
Configure environment variables in your ECS task definition:
```json
{
  "environment": [
    {
      "name": "FLASK_PORT",
      "value": "5000"
    },
    {
      "name": "FLASK_DEBUG", 
      "value": "false"
    }
  ]
}
```

### Secret Management
For sensitive configuration, use AWS Systems Manager Parameter Store or AWS Secrets Manager:

- **ECS Integration**: [Managing secrets in ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS Integration**: [Managing secrets in EKS](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

## Health Checks

The application can be monitored using the following endpoints:
- Health check: `GET /` (returns 200 OK when healthy)
- API health: `GET /api/hello` (returns JSON response when healthy)

## Container Security

- Application runs as non-root user (`appuser`)
- Only essential dependencies are installed
- Build artifacts are cleaned up during build process

## Troubleshooting

### Container Won't Start
1. Check if port 5000 is available on the host
2. Verify environment variables are correctly set
3. Review container logs: `docker logs <container_id>`

### Application Not Accessible
1. Ensure port mapping is correct: `-p <host_port>:<container_port>`
2. Verify firewall settings allow traffic on the mapped port
3. Check if `FLASK_HOST` is set to `0.0.0.0` (not `127.0.0.1`)

### Performance Issues
- For production, consider using a WSGI server like Gunicorn instead of the Flask development server
- Set `FLASK_DEBUG=false` in production
- Configure appropriate resource limits in your container orchestration platform