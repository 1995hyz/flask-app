# Docker Deployment Guide for Flask Application

## Overview
This document provides instructions for building and running the Flask web application in a Docker container.

## Application Details
- **Application Type:** Python Flask Web Application
- **Base Image:** Amazon Linux 2023
- **Python Version:** 3.9.25
- **Exposed Port:** 5000
- **Non-root User:** appuser

## Prerequisites
- Docker installed and running
- Access to the application source code

## Building the Docker Image

Build the Docker image from the repository root directory:

```bash
docker build -t flask-app:latest .
```

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app:latest
```

### Run with Environment Variables (Optional)

The application supports the following optional environment variables for configuration:

```bash
docker run -d \
  -p 5000:5000 \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  -e FLASK_DEBUG=False \
  --name flask-app \
  flask-app:latest
```

## Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_HOST` | Server bind address for Flask application | No | 0.0.0.0 |
| `FLASK_PORT` | Port number for Flask application to listen on | No | 5000 |
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be False in production) | No | True (in code) |

**Note:** The current application code has debug mode hardcoded to `True`. For production deployments, it's recommended to modify `app.py` to read these values from environment variables.

## Secret Handling

For production deployments with sensitive configuration:

- **Amazon ECS:** Use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) to securely inject secrets as environment variables
- **Amazon EKS:** Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption for secure secret management

## Accessing the Application

Once the container is running, access the application at:

- **Home Page:** http://localhost:5000/
- **About Page:** http://localhost:5000/about
- **API Endpoint:** http://localhost:5000/api/hello

## Container Management

### View Container Logs
```bash
docker logs flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Remove the Container
```bash
docker rm flask-app
```

### Remove the Image
```bash
docker rmi flask-app:latest
```

## Health Check

You can verify the application is running by checking the API endpoint:

```bash
curl http://localhost:5000/api/hello
```

Expected response:
```json
{"message": "Hello from Flask API!"}
```

## Production Considerations

⚠️ **Important:** The Flask development server is not suitable for production use. For production deployments, consider:

1. **Use a Production WSGI Server:** Replace the Flask development server with a production-grade WSGI server such as:
   - Gunicorn
   - uWSGI
   - Waitress

2. **Disable Debug Mode:** Set `FLASK_DEBUG=False` or modify the code to disable debug mode

3. **Example with Gunicorn:**
   
   Update `requirements.txt`:
   ```
   Flask==3.0.0
   Werkzeug==3.0.1
   gunicorn==21.2.0
   ```
   
   Update Dockerfile CMD:
   ```dockerfile
   CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "app:app"]
   ```

4. **Security:** Ensure all sensitive data is managed through environment variables and secrets management services

## Troubleshooting

### Container Fails to Start
- Check container logs: `docker logs flask-app`
- Verify port 5000 is not already in use: `netstat -an | grep 5000`

### Cannot Access Application
- Ensure the container is running: `docker ps`
- Verify port mapping is correct: `docker port flask-app`
- Check firewall rules allow traffic on port 5000

### Permission Issues
- The application runs as non-root user `appuser` for security
- Ensure file permissions are correctly set during the build

## Support

For issues related to:
- **Application Code:** Review the application source code and logs
- **Docker Build:** Check the Dockerfile and build logs
- **AWS Deployment:** Refer to AWS ECS/EKS documentation

## Additional Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
