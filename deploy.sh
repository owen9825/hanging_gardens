#!/bin/bash
set -e

BUCKET="hanging-gardens-website"

echo "Building…"
npm run build

echo "Uploading to s3://$BUCKET…"
# Cache images for a long time
aws s3 sync dist/ "s3://$BUCKET" --delete \
  --cache-control "max-age=31536000,public,immutable" \
  --exclude "*.html"

# Cache HTML files for a short time
aws s3 sync dist/ "s3://$BUCKET" --delete \
  --cache-control "no-cache" \
  --include "*.html" \
  --exclude "*"

echo "Uploaded built files to http://$BUCKET.s3-website-us-east-1.amazonaws.com"

echo "Invalidating CloudFront cache…"
aws cloudfront create-invalidation --distribution-id EVM4O351NWJ6T --paths "/index.html"
