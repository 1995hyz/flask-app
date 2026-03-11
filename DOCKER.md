# Docker Instructions for Flask Application

## Overview
This Flask web application has been containerized using Docker with Amazon Linux 2023 as the base image.

## Application Details
- **Base Image**: `public.ecr.aws/amazonlinux/amazonlinux:2023`
- **Python Version**: 3.9
- **Application Port**: 5000
- **User**: Non-root user (appuser)

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t flask-app .
```

## Running the Container

### Basic Run Command

```bash
docker run -d -p 5000:5000 --name flask-app flask-app
```

This will:
- Run the container in detached mode (`-d`)
- Map port 5000 on the host to port 5000 in the container (`-p 5000:5000`)
- Name the container `flask-app`

### Accessing the Application

Once the container is running, access the application at:
- **Home Page**: http://localhost:5000
- **About Page**: http://localhost:5000/about
- **API Endpoint**: http://localhost:5000/api/hello

## Environment Variables

The following environment variables can be configured (all optional):

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `FLASK_DEBUG` | Enable or disable Flask debug mode. Should be `False` in production for security. | `True` | No |
| `FLASK_PORT` | Port number for the Flask application to listen on | `5000` | No |
| `FLASK_HOST` | Host address for Flask to bind to. Use `0.0.0.0` to accept connections from any interface. | `0.0.0.0` | No |

### Example with Environment Variables

```bash
docker run -d -p 8080:8080 \
  -e FLASK_DEBUG=False \
  -e FLASK_PORT=8080 \
  -e FLASK_HOST=0.0.0.0 \
  --name flask-app \
  flask-app
```

**Note**: To use custom environment variables, you'll need to modify `app.py` to read from environment variables using `os.environ.get()`.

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

## Production Considerations

### Security Recommendations

1. **Debug Mode**: The application currently runs with `debug=True` in the source code. For production deployments, modify `app.py` to set `debug=False` or use environment variables to control this setting.

2. **Production WSGI Server**: The Flask development server is not suitable for production. Consider using a production-grade WSGI server like:
   - **Gunicorn**: `gunicorn -w 4 -b 0.0.0.0:5000 app:app`
   - **uWSGI**: `uwsgi --http 0.0.0.0:5000 --wsgi-file app.py --callable app`

3. **Secret Management**: For production deployments on AWS:
   - Use [AWS ECS Secrets](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html) with AWS Secrets Manager
   - Use [AWS EKS Secrets](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html) with AWS Secrets Manager or KMS encryption

### Health Check

You can add a health check to your Docker run command:

```bash
docker run -d -p 5000:5000 \
  --name flask-app \
  --health-cmd="curl -f http://localhost:5000/ || exit 1" \
  --health-interval=30s \
  --health-timeout=10s \
  --health-retries=3 \
  flask-app
```

## Troubleshooting

### Container Won't Start
Check the logs for errors:
```bash
docker logs flask-app
```

### Port Already in Use
If port 5000 is already in use, map to a different host port:
```bash
docker run -d -p 8080:5000 --name flask-app flask-app
```
Then access the application at http://localhost:8080

### Permission Issues
The application runs as a non-root user (`appuser`) for security. If you encounter permission issues with mounted volumes, ensure the files are readable by the container user.

## Application Structure

```
.
├── app.py              # Main Flask application
├── requirements.txt    # Python dependencies
├── templates/          # HTML templates
│   └── index.html     # Home page template
├── Dockerfile         # Docker build instructions
└── .dockerignore      # Files to exclude from build context
```

## Dependencies

The application uses the following Python packages:
- Flask 3.0.0
- Werkzeug 3.0.1

All dependencies are installed during the Docker build process from `requirements.txt`.

## Support

For issues related to:
- **Application code**: Review the application logs and source code
- **Docker build**: Check the Dockerfile and build logs
- **Container runtime**: Review Docker logs and container configuration
