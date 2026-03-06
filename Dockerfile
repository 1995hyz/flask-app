FROM public.ecr.aws/amazonlinux/amazonlinux:2023

# Update system and install Python 3
RUN dnf update -y && \
    dnf install -y python3 python3-pip python3-devel && \
    dnf clean all

# Create appuser
RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser && \
    dnf clean all

# Set working directory
WORKDIR /app

# Copy requirements and install dependencies
COPY --chown=appuser:appuser requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy application files
COPY --chown=appuser:appuser app.py .
COPY --chown=appuser:appuser templates/ templates/

# Switch to non-root user
USER appuser

# Expose Flask port
EXPOSE 5000

# Set environment variables with defaults
ENV FLASK_HOST=0.0.0.0
ENV FLASK_PORT=5000
ENV FLASK_DEBUG=False

# Run the application
CMD ["python3", "-c", "import os; from app import app; app.run(debug=os.getenv('FLASK_DEBUG', 'False').lower() == 'true', host=os.getenv('FLASK_HOST', '0.0.0.0'), port=int(os.getenv('FLASK_PORT', '5000')))"]
