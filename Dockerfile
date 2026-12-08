# Use Python 3.9 because protobuf-decoder fails to build on modern Python versions
FROM python:3.9-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    TZ=UTC

# Install system dependencies needed for C-extensions (pycryptodome, uvloop)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    python3-dev \
    curl \
    git \
    libssl-dev \
    libffi-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements and install them (Layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of your app files (app.py, templates, .pb2 files, etc.)
COPY . .

# Expose the port used by your app.py
EXPOSE 20000

# Increase file descriptor limit for high concurrency (matches your app.py logic)
RUN echo "fs.file-max = 65535" >> /etc/sysctl.conf

# Run the application
CMD ["python", "app.py"]