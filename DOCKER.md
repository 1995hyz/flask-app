# Flask Application - Docker Instructions

## Overview
This is a containerized Flask web application with the following features:
- HTML templating with Jinja2
- JSON API endpoints
- Static file serving
- Runs on port 5000

## Build the Docker Image
```bash
docker build -t flask-app .
```

## Run the Container

### Basic Run
```bash
docker run -p 5000:5000 flask-app
```

### Run with Custom Environment Variables (Optional)
```bash
docker run -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=false \
  flask-app
```

## Available Environment Variables
- `FLASK_HOST` - Host IP address for Flask server to bind to (optional, default: 0.0.0.0)
- `FLASK_PORT` - Port number for Flask server to listen on (optional, default: 5000)
- `FLASK_DEBUG` - Enable or disable Flask debug mode (optional, default: true)

## Application Routes
- `/` - Home page with interactive HTML template
- `/about` - Simple about page
- `/api/hello` - JSON API endpoint returning a hello message

## Access the Application
After starting the container, access the application at:
- **Main application**: http://localhost:5000
- **API endpoint**: http://localhost:5000/api/hello
- **About page**: http://localhost:5000/about

## Production Considerations
- The current configuration runs Flask's development server
- For production deployments, consider using a WSGI server like Gunicorn
- Set `FLASK_DEBUG=false` for production environments
- Configure proper logging and monitoring

## Security Features
- Container runs as non-root user (`appuser`)
- Minimal base image (Amazon Linux 2023)
- Only necessary dependencies installed
- No secrets or credentials in the image

## Secret Management
For applications requiring secrets or sensitive environment variables, recommend using:
- **Amazon ECS**: [ECS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **Amazon EKS**: [EKS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption support

## Container Health
The container exposes port 5000 and should respond to HTTP requests immediately upon startup.