FROM python:3.12

# Set environment variables to optimize Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    libglx-mesa0 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory
WORKDIR /app

# Copy the requirements file and add docker-py
COPY requirements.txt /app/
RUN pip install --upgrade pip && \
    pip install -r requirements.txt && \
    pip install docker

# Copy the rest of the application code
COPY . /app/

# Change to the proper directory containing manage.py
WORKDIR /app/3D_Manager

# Create directories for uploads and processed files
RUN mkdir -p /app/3D_Manager/media/3d_models && \
    mkdir -p /app/3D_Manager/media/Gcode_File && \
    mkdir -p /app/3D_Manager/media/temp && \
    chmod -R 777 /app/3D_Manager/media

# Expose the port
EXPOSE 8000

# Expose the port
EXPOSE 8000

# Run the application
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
