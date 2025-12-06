# Multi-stage Dockerfile for Flutter Web Application

# Stage 1: Build the Flutter web application
FROM ghcr.io/cirruslabs/flutter:stable AS build

# Build arguments for configuration
ARG API_BASE_URL=http://localhost:8080/api/v1

# Set working directory
WORKDIR /app

# Copy pubspec files
COPY pubspec.yaml pubspec.lock ./

# Get dependencies
RUN flutter pub get

# Copy the rest of the application
COPY . .

# Create .env file from build argument
RUN echo "API_BASE_URL=$API_BASE_URL" > .env

# Build the web application
RUN flutter build web --release

# Stage 2: Serve the application with Nginx
FROM nginx:alpine

# Environment variable for runtime API base URL configuration
ENV API_BASE_URL=http://localhost:8080/api/v1

# Copy the built web app from the build stage
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy the .env file to the web directory for runtime access
COPY --from=build /app/.env /usr/share/nginx/html/.env

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# Start with entrypoint
ENTRYPOINT ["/entrypoint.sh"]