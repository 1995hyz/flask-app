# Use Amazon Linux 2023 as base image
FROM public.ecr.aws/amazonlinux/amazonlinux:2023

# Update system and install Python 3
RUN dnf update -y && \
    dnf install -y python3 python3-pip python3-devel && \
    dnf clean all

# Create non-root user
RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser && \
    dnf clean all

# Set working directory
WORKDIR /app

# Copy requirements file
COPY --chown=appuser:appuser requirements.txt .

# Install Python dependencies
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy application files
COPY --chown=appuser:appuser app.py .
COPY --chown=appuser:appuser templates/ templates/

# Switch to non-root user
USER appuser

# Expose Flask port
EXPOSE 5000

# Set default environment variables
ENV FLASK_HOST=0.0.0.0
ENV FLASK_PORT=5000
ENV FLASK_DEBUG=False

# Run the application
CMD ["python3", "app.py"]
