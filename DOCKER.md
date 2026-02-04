# Docker Instructions for Flask Application

## Running the Application

The Flask application has been successfully containerized and is ready to use.

### Build the Docker Image
```bash
docker build -t flask-app .
```

### Run the Container
```bash
docker run -p 5000:5000 flask-app
```

### Access the Application
- Open your browser and navigate to `http://localhost:5000`
- Available routes:
  - `/` - Home page with HTML template
  - `/about` - Simple about page  
  - `/api/hello` - JSON API endpoint

### Container Details
- **Base Image:** Amazon Linux 2023
- **Python Version:** Python 3 (latest available)
- **Port:** 5000
- **User:** Non-root user (appuser) for security
- **Dependencies:** Flask 3.0.0 and Werkzeug 3.0.1

### Security Features
- Runs as non-root user for enhanced security
- Minimal base image with only required dependencies
- Production environment configuration

### Stopping the Container
Press `Ctrl+C` to stop the running container, or use:
```bash
docker stop <container_id>
```

The application is ready for deployment in any Docker-compatible environment.