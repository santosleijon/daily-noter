#!/bin/sh
set -eu

if [ -n "${VITE_API_URL:-}" ]; then
  ESCAPED_API_URL="$(printf '%s' "$VITE_API_URL" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  cat <<EOF > /usr/share/nginx/html/config.js
window.__CONFIG__ = {
  VITE_API_URL: "$ESCAPED_API_URL"
};
EOF
else
  echo "Warning: VITE_API_URL is not set; frontend will fall back to build-time default." >&2
  cat <<EOF > /usr/share/nginx/html/config.js
window.__CONFIG__ = {};
EOF
fi
