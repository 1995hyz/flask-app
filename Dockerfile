FROM public.ecr.aws/amazonlinux/amazonlinux:2023

# Update system and install Python 3
RUN dnf update -y && \
    dnf install -y python3 python3-pip python3-devel && \
    dnf clean all

# Create appuser
RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser

# Set working directory
WORKDIR /app

# Copy requirements first for better caching
COPY --chown=appuser:appuser requirements.txt ./

# Install Python dependencies
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy application code
COPY --chown=appuser:appuser . .

# Switch to appuser
USER appuser

# Expose port 5000
EXPOSE 5000

# Set default environment variables
ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1

# Run the application
CMD ["python3", "app.py"]