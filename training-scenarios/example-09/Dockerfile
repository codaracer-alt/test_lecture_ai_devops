# ============================================
# Multi-service Dockerfile
# Services: API (Python), Worker (Python), Nginx
# ============================================

FROM ubuntu:22.04

# Install everything we might need
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    nginx \
    curl \
    wget \
    vim \
    net-tools \
    htop \
    git \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy everything
COPY . /app

# Install Python dependencies
RUN pip3 install flask==3.0.0 \
    gunicorn==21.2.0 \
    celery==5.3.4 \
    redis==5.0.1 \
    psycopg2==2.9.9 \
    requests==2.31.0 \
    boto3==1.33.0 \
    pydantic==2.5.0 \
    sqlalchemy==2.0.23 \
    alembic==1.13.0 \
    pytest==7.4.3 \
    black==23.12.0 \
    flake8==6.1.0 \
    mypy==1.7.1

# Copy nginx config
COPY nginx.conf /etc/nginx/nginx.conf

# Create log directories
RUN mkdir -p /var/log/app /var/log/worker /var/log/nginx

# Expose all ports
EXPOSE 80 443 5000 8000 8080 9090

# Environment variables
ENV FLASK_APP=app.py
ENV FLASK_ENV=production
ENV PYTHONUNBUFFERED=1
ENV DATABASE_URL=postgresql://user:password@db:5432/myapp
ENV REDIS_URL=redis://redis:6379/0
ENV SECRET_KEY=super-secret-key-do-not-use-in-production
ENV AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
ENV AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY

# Start everything with a shell script
COPY start.sh /start.sh
RUN chmod +x /start.sh

# Run as root (needed for nginx)
CMD ["/start.sh"]
