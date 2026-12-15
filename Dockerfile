
# syntax=docker/dockerfile:1
# check=error=true

ARG RUBY_VERSION=3.3.5

# ==========================================
# Base image
# ==========================================
FROM ruby:${RUBY_VERSION}-slim AS base

WORKDIR /rails

# Runtime dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    libjemalloc2 \
    libvips \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development"

# ==========================================
# Build stage
# ==========================================
FROM base AS build

# Build dependencies + Node.js 20
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libyaml-dev \
    pkg-config \
    curl \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install --no-install-recommends -y nodejs \
    && rm -rf /var/lib/apt/lists/*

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
# Render BuildKit secret:
# ID: rails_master_key
# Value: contents of config/credentials/production.key

RUN --mount=type=secret,id=rails_master_key,dst=/run/secrets/rails_master_key,required=true \
    set -e && \
    test -s /run/secrets/rails_master_key && \
    export RAILS_MASTER_KEY="$(cat /run/secrets/rails_master_key)" && \
    export SECRET_KEY_BASE_DUMMY=1 && \
    ./bin/rails assets:precompile

# ==========================================
# Production image
# ==========================================
FROM base AS final

# Copy gems
COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"

# Copy application
COPY --from=build /rails /rails

# Create Rails user and required directories
RUN groupadd --system --gid 1000 rails && \
    useradd --system --uid 1000 --gid rails \
    --create-home --shell /bin/bash rails && \
    mkdir -p /rails/tmp /rails/log /rails/storage /rails/db && \
    chown -R rails:rails /rails

# Production environment
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development" \
    RAILS_LOG_TO_STDOUT="1"

USER 1000:1000

# Start Rails
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

EXPOSE 80

CMD ["./bin/thrust", "./bin/rails", "server"]
