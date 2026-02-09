# Docker Deployment Guide for Flask Application

## Overview
This Flask application has been successfully containerized and is ready for deployment to AWS ECS or other container orchestration platforms.

## Application Details
- **Framework**: Flask 3.0.0
- **Python Version**: 3.9
- **Port**: 5000
- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023

## Available Routes
- `/` - Home page with HTML template and JavaScript API test
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint returning a greeting message

## Environment Variables

The following environment variables can be configured at runtime:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Host interface for the application to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for the Flask application | `5000` | No |
| `FLASK_DEBUG` | Enable or disable Flask debug mode | `False` | No |

## Running the Container

### Local Development
```bash
# Build the image
docker build -t flask-app .

# Run the container
docker run -p 5000:5000 flask-app

# Run with custom environment variables
docker run -p 8080:8080 -e FLASK_PORT=8080 flask-app
```

### Access the Application
- Open your browser and navigate to: `http://localhost:5000`
- Test the API endpoint: `http://localhost:5000/api/hello`
- Visit the about page: `http://localhost:5000/about`

## AWS ECS Deployment

### Task Definition Requirements
- **CPU**: 256 units (minimum)
- **Memory**: 512 MB (minimum)
- **Port Mappings**: Container port 5000 → Host port 5000
- **Network Mode**: awsvpc (recommended)

### Example ECS Task Definition Snippet
```json
{
  "family": "flask-app",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "flask-app",
      "image": "your-ecr-repo/flask-app:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "FLASK_DEBUG",
          "value": "False"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/flask-app",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

## Security Features
- ✅ Runs as non-root user (`appuser`)
- ✅ Minimal base image (Amazon Linux 2023)
- ✅ No hardcoded secrets or credentials
- ✅ Debug mode disabled by default
- ✅ Proper file permissions with `--chown`

## Logging
The application logs to stdout/stderr, making it compatible with AWS CloudWatch Logs and other container logging solutions.

## Health Check
The application doesn't include a built-in health check endpoint. Consider adding a `/health` endpoint for production deployments.

## Production Considerations
1. **WSGI Server**: The current setup uses Flask's development server. For production, consider using a proper WSGI server like Gunicorn:
   ```dockerfile
   # Add to requirements.txt: gunicorn==21.2.0
   # Change CMD to: CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]
   ```

2. **Load Balancing**: Configure an Application Load Balancer (ALB) for production traffic.

3. **Auto Scaling**: Set up ECS service auto-scaling based on CPU/memory metrics.

4. **Secrets Management**: Use AWS Secrets Manager or Systems Manager Parameter Store for any future secrets.

## Troubleshooting
- **Port Issues**: Ensure the FLASK_PORT environment variable matches the exposed port
- **Permission Errors**: The application runs as `appuser` - ensure file permissions are correct
- **Network Issues**: Verify security group rules allow traffic on the configured port