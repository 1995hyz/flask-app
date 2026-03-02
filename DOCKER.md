# Docker Container Instructions

## Flask Application Container

This document describes how to build and run the containerized Flask application.

### Prerequisites

- Docker installed and running
- Network access for building (to download dependencies)

### Building the Image

```bash
docker build -t flask-app .
```

### Running the Container

#### Basic Run
```bash
docker run -d -p 5000:5000 --name flask-app-container flask-app
```

#### Run with Environment Variables (Optional)
```bash
docker run -d -p 5000:5000 \
  --name flask-app-container \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  flask-app
```

### Environment Variables

The application supports the following optional environment variables:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for Flask application to listen on | 5000 | No |
| `FLASK_DEBUG` | Enable/disable Flask debug mode | true (in code) | No |
| `FLASK_HOST` | Host interface for Flask application to bind to | 0.0.0.0 | No |

### Accessing the Application

Once running, the application will be available at:
- **Home Page**: http://localhost:5000/
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

### Container Details

- **Base Image**: public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: appuser (non-root)
- **Working Directory**: /app

### Security Considerations

- Container runs as non-root user (`appuser`)
- No sensitive credentials are embedded in the image
- For production deployments, consider:
  - Disabling debug mode via environment variable
  - Using a production WSGI server instead of Flask's development server
  - Implementing proper logging configuration

### Secret Management

For handling sensitive environment variables in AWS:
- **ECS**: Use [AWS Systems Manager Parameter Store or AWS Secrets Manager](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS**: Use [AWS Secrets Manager integration or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

### Troubleshooting

#### Container won't start
- Check if port 5000 is available on the host
- Verify the image was built successfully
- Check container logs: `docker logs flask-app-container`

#### Application not responding
- Ensure the container is running: `docker ps`
- Verify port mapping is correct
- Check application logs for errors

### Stopping the Container

```bash
docker stop flask-app-container
docker rm flask-app-container
```