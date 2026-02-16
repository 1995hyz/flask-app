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

# Copy requirements first for better Docker layer caching
COPY --chown=appuser:appuser requirements.txt .

# Install Python dependencies
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy application files
COPY --chown=appuser:appuser . .

# Switch to appuser
USER appuser

# Expose Flask port
EXPOSE 5000

# Run the Flask application
CMD ["python3", "app.py"]