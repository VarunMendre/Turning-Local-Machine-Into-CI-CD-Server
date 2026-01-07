#!/bin/bash
set -e

PROJECT_DIR="/e/VARUN/NodeJs_crash_course/NodeJs/projects/StorageApp-Frontend"
DIST_DIR="$PROJECT_DIR/dist"
S3_BUCKET="s3://storageapp-frontend-s3-bucket"
CF_DIST_ID=""

cd "$PROJECT_DIR"

CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "main" ]; then
  echo "❌ Deployment allowed only from main branch"
  exit 1
fi

# Save current commit hash
PREV_COMMIT=$(git rev-parse HEAD)

echo "Fetching latest code..."
git fetch origin
git reset --hard origin/main

NEW_COMMIT=$(git rev-parse HEAD)

# Check if package-lock.json changed
if git diff --name-only "$PREV_COMMIT" "$NEW_COMMIT" | grep -q "package-lock.json"; then
  echo "📦 package-lock.json changed — installing dependencies..."
  npm ci
else
  echo "⏩ package-lock.json unchanged — skipping npm ci"
fi

echo "Building client application..."
npm run build

echo "Syncing frontend to S3..."
aws s3 sync "$DIST_DIR" "$S3_BUCKET" --delete

echo "Invalidating CloudFront cache..."
aws cloudfront create-invalidation \
  --distribution-id "$CF_DIST_ID" \
  --paths "//index.html"

echo "Frontend deployed successfully ✅"
