FROM python:3.9-slim

# Set the working directory in the container
WORKDIR /app

# Copy the dependencies file to the working directory
COPY requirements.txt .

# Install any needed packages specified in requirements.txt
# Using --no-cache-dir reduces the image size and leverages Docker's build cache.
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application code from the build context to the working directory
COPY . .

# Define the command to run on container startup
ENTRYPOINT [ "python", "query.py" ]
