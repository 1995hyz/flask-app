# Docker Deployment Guide for Flask Application

## Overview

This Flask web application has been containerized using Docker and is ready for deployment to AWS container services (ECS, EKS, or App Runner).

## Container Details

- **Base Image:** `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version:** 3.9.25
- **Application Port:** 5000
- **User:** Non-root user (appuser)
- **Working Directory:** `/app`

## Building the Docker Image

To build the Docker image locally:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command

```bash
docker run -p 5000:5000 flask-app
```

### Run with Custom Port

```bash
docker run -p 8080:5000 flask-app
```

This maps host port 8080 to container port 5000.

## Environment Variables

The application currently uses hardcoded configuration values. For production deployments, consider externalizing these values:

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_PORT` | Port number for Flask application | 5000 | No |
| `FLASK_HOST` | Host address to bind to | 0.0.0.0 | No |
| `FLASK_DEBUG` | Enable/disable debug mode | True | No |

**Note:** Debug mode should be disabled in production (`FLASK_DEBUG=False`).

### Running with Environment Variables

```bash
docker run -p 5000:5000 \
  -e FLASK_DEBUG=False \
  flask-app
```

## Application Endpoints

- **`/`** - Home page with HTML template
- **`/about`** - About page
- **`/api/hello`** - JSON API endpoint

## Testing the Application

Once the container is running, test the endpoints:

```bash
# Test home page
curl http://localhost:5000/

# Test API endpoint
curl http://localhost:5000/api/hello

# Test about page
curl http://localhost:5000/about
```

## Production Considerations

### 1. WSGI Server

The application currently uses Flask's built-in development server. For production, use a production-grade WSGI server:

**Option A: Gunicorn (Recommended)**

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

**Option B: uWSGI**

Update `requirements.txt`:
```
Flask==3.0.0
Werkzeug==3.0.1
uwsgi==2.0.23
```

Update Dockerfile CMD:
```dockerfile
CMD ["uwsgi", "--http", "0.0.0.0:5000", "--wsgi-file", "app.py", "--callable", "app", "--processes", "4", "--threads", "2"]
```

### 2. Disable Debug Mode

Modify `app.py` to disable debug mode in production:

```python
import os

if __name__ == '__main__':
    debug_mode = os.getenv('FLASK_DEBUG', 'False').lower() == 'true'
    app.run(debug=debug_mode, host='0.0.0.0', port=5000)
```

### 3. Health Check Endpoint

Add a health check endpoint to `app.py`:

```python
@app.route('/health')
def health():
    return jsonify({'status': 'healthy'}), 200
```

## AWS Deployment

### Amazon ECS

1. **Push image to Amazon ECR:**
   ```bash
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
   docker tag flask-app:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
   docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
   ```

2. **Create ECS Task Definition:**
   - Container port: 5000
   - Memory: 512 MB (minimum)
   - CPU: 256 (0.25 vCPU)

3. **Environment Variables in ECS:**
   - Use ECS task definition to set environment variables
   - For secrets, use [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)

### Amazon EKS

1. **Create Kubernetes Deployment:**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: flask-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: flask-app
  template:
    metadata:
      labels:
        app: flask-app
    spec:
      containers:
      - name: flask-app
        image: <account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest
        ports:
        - containerPort: 5000
        env:
        - name: FLASK_DEBUG
          value: "False"
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
```

2. **Create Service:**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: flask-app-service
spec:
  type: LoadBalancer
  ports:
  - port: 80
    targetPort: 5000
  selector:
    app: flask-app
```

3. **For secrets in EKS:**
   - Use [AWS Secrets Manager](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) or KMS encryption

### AWS App Runner

1. **Create App Runner service:**
   ```bash
   aws apprunner create-service \
     --service-name flask-app \
     --source-configuration '{
       "ImageRepository": {
         "ImageIdentifier": "<account-id>.dkr.ecr.us-east-1.amazonaws.com/flask-app:latest",
         "ImageRepositoryType": "ECR",
         "ImageConfiguration": {
           "Port": "5000",
           "RuntimeEnvironmentVariables": {
             "FLASK_DEBUG": "False"
           }
         }
       },
       "AutoDeploymentsEnabled": true
     }' \
     --instance-configuration '{
       "Cpu": "1 vCPU",
       "Memory": "2 GB"
     }'
   ```

## Security Best Practices

1. **Non-root User:** The container runs as `appuser` (non-root) for security
2. **Secrets Management:** 
   - Never hardcode secrets in the Dockerfile or source code
   - Use AWS Secrets Manager or Parameter Store for sensitive data
   - Reference: [ECS Secrets](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) | [EKS Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)
3. **Image Scanning:** Scan images for vulnerabilities using Amazon ECR image scanning
4. **Network Security:** Use security groups and network policies to restrict access
5. **Disable Debug Mode:** Always set `FLASK_DEBUG=False` in production

## Logging

The application logs to stdout/stderr, which is compatible with:
- **ECS:** Logs are automatically sent to CloudWatch Logs
- **EKS:** Use Fluent Bit or CloudWatch Container Insights
- **App Runner:** Logs are automatically available in CloudWatch

## Troubleshooting

### Container fails to start

Check logs:
```bash
docker logs <container-id>
```

### Port already in use

Change the host port mapping:
```bash
docker run -p 8080:5000 flask-app
```

### Permission denied errors

Ensure the container is running as `appuser` and has proper file permissions.

## Resource Requirements

**Minimum:**
- CPU: 0.25 vCPU
- Memory: 256 MB

**Recommended:**
- CPU: 0.5 vCPU
- Memory: 512 MB

## Support

For issues related to:
- **Application code:** Review `app.py` and application logs
- **Docker build:** Check Dockerfile and build logs
- **AWS deployment:** Consult AWS documentation for ECS, EKS, or App Runner
