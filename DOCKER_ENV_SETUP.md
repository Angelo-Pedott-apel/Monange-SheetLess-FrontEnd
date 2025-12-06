# Docker Environment Variables Configuration

## Overview

The application now supports configurable API base URLs through Docker environment variables using `flutter_dotenv`.

## Methods to Set API_BASE_URL

### 1. Docker Build-Time (via `ARG`)

Build with a custom API URL:

```bash
docker build -t anual-project-2026:latest \
  --build-arg API_BASE_URL=https://api.production.com/api/v1 .
```

### 2. Docker Runtime (via `ENV`)

Run a container with a custom API URL:

```bash
docker run -it --rm -p 8080:80 \
  -e API_BASE_URL=https://api.production.com/api/v1 \
  anual-project-2026:latest
```

### 3. Docker Compose

Define in `docker-compose.yml` or pass via environment:

```bash
# Using .env file in the same directory as docker-compose.yml
API_BASE_URL=https://api.production.com/api/v1 docker-compose up --build

# Or override in the compose file
docker-compose up --build -e API_BASE_URL=https://api.production.com/api/v1
```

### 4. .env.local File

Create a `.env` file in the project root (already added to `.gitignore`):

```env
API_BASE_URL=http://localhost:8080/api/v1
```

## Priority Order

The API base URL is resolved in this order:

1. **Environment variables** loaded from `.env` file (via `flutter_dotenv`)
2. **localStorage** (if previously set in the browser)
3. **Default**: `http://localhost:8080/api/v1`

## Local Development

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```

2. Update the `API_BASE_URL` in `.env` to match your backend:
   ```env
   API_BASE_URL=http://localhost:8080/api/v1
   ```

3. Run the app:
   ```bash
   flutter run -d chrome
   ```

## Docker Compose Examples

### Production Build

```bash
API_BASE_URL=https://api.production.com/api/v1 docker-compose up --build
```

### Local Backend

```bash
API_BASE_URL=http://backend:8080/api/v1 docker-compose up --build
```

### From .env file

Create `.env` file:
```env
API_BASE_URL=http://localhost:8080/api/v1
```

Then run:
```bash
docker-compose up --build
```

## Implementation Details

- **flutter_dotenv**: Loads environment variables from `.env` file at app startup
- **main.dart**: Initializes `dotenv` before running the app
- **api_service.dart**: Reads from `dotenv.env['API_BASE_URL']` with fallback options
- **Dockerfile**: Creates `.env` from `ARG` during build, updates at runtime via entrypoint

## Troubleshooting

### API requests still going to localhost

1. Check that `.env` file exists in the app root
2. Verify the `API_BASE_URL` value in `.env`
3. Clear browser cache and localStorage
4. Rebuild and restart: `docker-compose down && docker-compose up --build`

### Testing the API URL

In the browser console, check:
```javascript
// The API base URL should be set correctly
console.log('API Base URL:', localStorage.getItem('API_BASE_URL'));
```
