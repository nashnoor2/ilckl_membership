#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$ROOT_DIR/.cloudflare/output/v1"
WORKER_DIR="$OUT_DIR/workers/default"
BUILD_WEB="$ROOT_DIR/build/web"

if [[ ! -f "$BUILD_WEB/index.html" ]]; then
  echo "build/web/index.html not found. Run 'flutter build web' first." >&2
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$WORKER_DIR/bundle" "$WORKER_DIR/assets"

cp -R "$BUILD_WEB/." "$WORKER_DIR/assets/"
cp "$ROOT_DIR/cloudflare/worker.js" "$WORKER_DIR/bundle/worker.js"

cat > "$OUT_DIR/config.json" <<'JSON'
{"producer":{"name":"cf","version":"1.4.0"},"buildContext":{"isPreview":false}}
JSON

cat > "$WORKER_DIR/worker.config.json" <<'JSON'
{
  "name": "ilckl-membership",
  "compatibilityDate": "2026-12-27",
  "assets": {
    "notFoundHandling": "single-page-application",
    "runWorkerFirst": ["/api/v1", "/api/v1/*"]
  },
  "domains": [
    {
      "hostname": "dashboard.ilckl.org.my",
      "production": true,
      "previews": false
    }
  ],
  "observability": {
    "enabled": true,
    "traces": {
      "enabled": true
    }
  },
  "env": {
    "ASSETS": {
      "type": "assets"
    }
  },
  "manifest": {
    "type": "complete",
    "mainModule": "worker.js",
    "modules": {
      "worker.js": {
        "type": "esm"
      }
    }
  }
}
JSON

npx --yes cf deploy --prebuilt "$@"
