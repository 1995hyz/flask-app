FROM public.ecr.aws/amazonlinux/amazonlinux:2023

# Update system and install Python 3
RUN dnf update -y && \
    dnf install -y python3 python3-pip python3-devel shadow-utils && \
    dnf clean all

# Create non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Set working directory
WORKDIR /app

# Copy requirements first for better layer caching
COPY --chown=appuser:appuser requirements.txt .

# Install Python dependencies
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy application code
COPY --chown=appuser:appuser . .

# Switch to non-root user
USER appuser

# Expose Flask default port
EXPOSE 5000

# Set environment variables with defaults
ENV FLASK_DEBUG=False \
    FLASK_PORT=5000 \
    FLASK_HOST=0.0.0.0

# Run the application
CMD ["python3", "app.py"]
