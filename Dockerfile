# syntax=docker/dockerfile:1


# Build and runtime stage for Python app
FROM python:3.13-slim
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

ARG USER_ID=0
ARG GROUP_ID=0

# Create a non-root user if USER_ID is not 0
RUN if [ $USER_ID -ne 0 ] && [ $GROUP_ID -ne 0 ]; then \
    groupadd -g $GROUP_ID appgroup && \
    useradd -m -u $USER_ID -g $GROUP_ID appuser; \
    fi

# Set up the working directory
WORKDIR /srv/namubufferi/

# Install pipenv temporarily to generate requirements.txt
RUN pip install --no-cache-dir pipenv

# Copy Pipfile and Pipfile.lock
COPY Pipfile Pipfile.lock ./

# Generate requirements.txt from Pipfile and replace psycopg2 with psycopg2-binary
RUN pipenv requirements > requirements.txt && \
    sed -i 's/psycopg2/psycopg2-binary/' requirements.txt

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Remove pipenv as it's no longer needed
RUN pip uninstall -y pipenv

# Copy application code
COPY . .


# Copy the entrypoint script
COPY docker-entrypoint.sh /srv/namubufferi/docker-entrypoint.sh

# Set correct permissions for the entrypoint script
RUN chmod +x /srv/namubufferi/docker-entrypoint.sh

# Create necessary directories and set permissions
RUN mkdir -p /srv/namubufferi/data /srv/namubufferi/staticfiles && \
    chmod -R 777 /srv/namubufferi/data /srv/namubufferi/staticfiles

# Switch to non-root user if USER_ID is not 0
USER ${USER_ID:-0}

ENTRYPOINT ["/srv/namubufferi/docker-entrypoint.sh"]
CMD ["python", "manage.py", "runserver", "0:8081"]
