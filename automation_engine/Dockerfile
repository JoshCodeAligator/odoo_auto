# Dockerfile for Rails API application
FROM ruby:3.2.0

# Install dependencies
RUN apt-get update -qq \
    && apt-get install -y build-essential nodejs postgresql-client libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Cache and install gems
COPY Gemfile* ./
RUN bundle install --jobs 4 --retry 3

# Copy the rest of the application code
COPY . .

# generate binstubs with Rakefile present
# Rails 7 changed the task name
RUN bundle exec rails app:update:bin

# Default command to run the Rails server
CMD ["bundle", "exec", "rails", "s", "-b", "0.0.0.0"]
