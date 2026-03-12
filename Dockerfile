FROM --platform=linux/arm64 ruby:3.2-slim

RUN apt-get update -qq && apt-get install -y nodejs postgresql-client && gem install rails
