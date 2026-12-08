FROM python:3.11-slim

# Set environment variables for Python
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    TZ=UTC

# Install system dependencies needed for pycryptodome and compilation
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    python3-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements and install python packages
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of your application files
COPY . .

# Expose the port your app uses (default 20000)
EXPOSE 20000

# Increase file descriptor limit for high concurrency (matches your app.py logic)
RUN echo "fs.file-max = 65535" >> /etc/sysctl.conf

# Run the app
CMD ["python", "app.py"]