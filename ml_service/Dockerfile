# Dockerfile for Python ML microservice
FROM python:3.11-slim

# Install system dependencies
RUN pip install --upgrade pip

WORKDIR /app

# Dependencies for the service
COPY requirements.txt ./
RUN pip install -r requirements.txt

# Copy application code
COPY . .

# Expose default port
EXPOSE 5000

# Run the Flask app
CMD ["python", "app.py"]
