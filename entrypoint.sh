#!/bin/sh
set -e

if [ ! -z "$API_BASE_URL" ]; then
  echo "API_BASE_URL=$API_BASE_URL" > /usr/share/nginx/html/.env
fi

exec nginx -g "daemon off;"