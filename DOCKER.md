# Docker Documentation for Flask Application

## Overview
This Flask web application has been containerized using Docker with Amazon Linux 2023 as the base image.

## Application Details
- **Base Image:** public.ecr.aws/amazonlinux/amazonlinux:2023
- **Python Version:** 3.9
- **Framework:** Flask 3.0.0
- **Application Port:** 5000
- **User:** appuser (non-root)

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run
To start the container with default settings:

```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

### Run with Environment Variables (Optional)
You can customize the Flask application behavior using environment variables:

```bash
docker run -d -p 5000:5000 \
  -e FLASK_DEBUG=false \
  -e FLASK_HOST=0.0.0.0 \
  -e FLASK_PORT=5000 \
  --name flask-app \
  flask-app
```

### Run in Interactive Mode
For debugging or development:

```bash
docker run -it -p 5000:5000 --name flask-app flask-app
```

## Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode (should be `false` in production) | No | `true` (hardcoded in app.py) |
| `FLASK_HOST` | Host address for Flask server to bind to | No | `0.0.0.0` |
| `FLASK_PORT` | Port number for Flask server to listen on | No | `5000` |

**Note:** The current implementation has debug mode and port hardcoded in `app.py`. To use environment variables, you would need to modify the application code to read from `os.environ`.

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

### View Real-time Logs
```bash
docker logs -f flask-app
```

### Stop the Container
```bash
docker stop flask-app
```

### Start the Container
```bash
docker start flask-app
```

### Remove the Container
```bash
docker rm -f flask-app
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

## Production Deployment Recommendations

### 1. **Disable Debug Mode**
The application currently runs with `debug=True` hardcoded. For production:
- Modify `app.py` to read debug mode from environment variable
- Set `FLASK_DEBUG=false` in production environments

### 2. **Use a Production WSGI Server**
The Flask development server is not suitable for production. Consider using:
- **Gunicorn:** `gunicorn -w 4 -b 0.0.0.0:5000 app:app`
- **uWSGI:** `uwsgi --http 0.0.0.0:5000 --wsgi-file app.py --callable app`

Example Dockerfile modification for Gunicorn:
```dockerfile
RUN pip3 install --no-cache-dir gunicorn
CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]
```

### 3. **Secret Management**
For production deployments on AWS:
- Use [AWS ECS Secrets](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) with AWS Secrets Manager
- Use [AWS EKS Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) with AWS Secrets Manager or KMS encryption

### 4. **Logging**
The application logs to stdout/stderr, which is compatible with:
- Docker logs
- AWS CloudWatch Logs (when deployed to ECS/EKS)
- Other container orchestration platforms

### 5. **Resource Limits**
When deploying to production, set appropriate resource limits:

```bash
docker run -d -p 5000:5000 \
  --memory="512m" \
  --cpus="0.5" \
  --name flask-app \
  flask-app
```

## Deployment to AWS

### Amazon ECS (Elastic Container Service)
1. Push the image to Amazon ECR
2. Create an ECS task definition with the image
3. Configure environment variables in the task definition
4. Deploy to ECS Fargate or EC2

### Amazon EKS (Elastic Kubernetes Service)
1. Push the image to Amazon ECR
2. Create Kubernetes deployment and service manifests
3. Use ConfigMaps for configuration
4. Use Secrets for sensitive data

## Troubleshooting

### Container Exits Immediately
Check logs: `docker logs flask-app`

### Port Already in Use
Change the host port mapping:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app
```

### Permission Issues
The container runs as non-root user `appuser`. Ensure any mounted volumes have appropriate permissions.

## Security Considerations

- ✅ Container runs as non-root user (appuser)
- ✅ Minimal base image (Amazon Linux 2023)
- ✅ No unnecessary packages installed
- ⚠️ Debug mode should be disabled in production
- ⚠️ Consider using a production WSGI server

## Support

For issues or questions related to the containerization process, refer to the AWS Transform documentation.
