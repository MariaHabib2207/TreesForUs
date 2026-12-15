
# syntax=docker/dockerfile:1
# check=error=true

ARG RUBY_VERSION=3.3.5

# ==========================================
# Base image
# ==========================================
FROM docker.io/library/ruby:${RUBY_VERSION}-slim AS base

WORKDIR /rails

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    libjemalloc2 \
    libvips \
    sqlite3 && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

RUN --mount=type=secret,id=rails_master_key,dst=/run/secrets/rails_master_key,required=true \
    sha256sum /run/secrets/rails_master_key
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development"

# ==========================================
# Build stage
# ==========================================
FROM base AS build

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libyaml-dev \
    pkg-config \
    curl && \
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install --no-install-recommends -y nodejs && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

# Install Ruby dependencies
COPY Gemfile Gemfile.lock ./

COPY vendor/ ./vendor/

RUN bundle install && \
    rm -rf ~/.bundle/ \
    "${BUNDLE_PATH}"/ruby/*/cache \
    "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    bundle exec bootsnap precompile --gemfile

# Install JavaScript dependencies
COPY package.json package-lock.json ./

RUN npm ci

# Copy application source
COPY . .

# Precompile Bootsnap
RUN bundle exec bootsnap precompile app/ lib/

# ==========================================
# Precompile Rails assets
# ==========================================
# Render Secret File:
# Filename: rails_master_key
# Contents: config/master.key

RUN --mount=type=secret,id=rails_master_key,dst=/run/secrets/rails_master_key,required=true \
    export RAILS_MASTER_KEY="$(cat /run/secrets/rails_master_key)" && \
    export SECRET_KEY_BASE_DUMMY=1 && \
    ./bin/rails assets:precompile

# ==========================================
# Production image
# ==========================================
FROM base AS final

# Copy installed gems
COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"

# Copy application
COPY --from=build /rails /rails

# Create non-root Rails user
RUN groupadd --system --gid 1000 rails && \
    useradd rails \
    --uid 1000 \
    --gid 1000 \
    --create-home \
    --shell /bin/bash && \
    mkdir -p /rails/tmp /rails/log /rails/storage /rails/db && \
    chown -R rails:rails /rails

# Rails runtime environment
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development"

USER 1000:1000

# Rails Docker entrypoint
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

EXPOSE 80

CMD ["./bin/thrust", "./bin/rails", "server"]
