# Dockerfile for Rails API application
FROM ruby:3.2

# Install dependencies
RUN apt-get update -qq \
    && apt-get install -y nodejs postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Cache and install gems
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

# Copy the rest of the application code
COPY . .

# Default command to run the Rails server
CMD ["bundle", "exec", "rails", "s", "-b", "0.0.0.0"]
