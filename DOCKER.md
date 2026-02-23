# Docker Documentation for Flask Application

## Overview
This is a containerized Flask web application that serves HTML templates and provides JSON API endpoints.

## Build Instructions

### Prerequisites
- Docker installed and running

### Building the Image
```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command
```bash
docker run -p 5000:5000 flask-app
```

### With Environment Variables
```bash
docker run -p 8080:8080 \
  -e FLASK_PORT=8080 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  flask-app
```

## Environment Variables

The application supports the following environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_HOST` | Host address for Flask to bind to | `0.0.0.0` | No |
| `FLASK_PORT` | Port number for the Flask application | `5000` | No |
| `FLASK_DEBUG` | Debug mode flag (true/false) | `False` | No |

**Important Notes:**
- Set `FLASK_DEBUG=false` in production environments
- For containerized deployments, keep `FLASK_HOST=0.0.0.0`
- Map the container port to your desired host port using `-p host_port:container_port`

## Application Endpoints

Once running, the application provides:

- **Home Page**: `http://localhost:5000/` - HTML template with API test button
- **About Page**: `http://localhost:5000/about` - Simple about page  
- **API Endpoint**: `http://localhost:5000/api/hello` - JSON API response

## Secret Management

For production deployments on AWS:
- Use [AWS ECS with Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) for secret environment variables
- Use [AWS EKS with Secrets Manager or KMS](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) for Kubernetes deployments

## Health Check

The application runs on the specified port and can be health-checked by making a GET request to any of the endpoints:

```bash
# Health check example
curl http://localhost:5000/api/hello
# Expected response: {"message":"Hello from Flask API!"}
```

## Production Considerations

**WSGI Server**: For production deployments, consider using a production WSGI server:
```dockerfile
# Add to Dockerfile for production
RUN pip install gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]
```

## Security

- The application runs as a non-root user (`appuser`)
- Only necessary packages are installed
- Build artifacts are cleaned up to minimize image size