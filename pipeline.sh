#!/bin/bash
# ================================================
# NoteFlow — CI/CD Pipeline Script
# Simulates a basic CI/CD workflow locally
# Usage: bash pipeline.sh
# ================================================

APP_NAME="noteflow-app"
PORT=8080
IMAGE_TAG="latest"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

PASS=0
FAIL=0

print_header() {
  echo ""
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${BLUE}  $1${NC}"
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

check() {
  if [ $? -eq 0 ]; then
    echo -e "  ${GREEN}✅ $1${NC}"
    PASS=$((PASS+1))
  else
    echo -e "  ${RED}❌ $1${NC}"
    FAIL=$((FAIL+1))
  fi
}

# ─────────────────────────────────────────────
# STAGE 1: LINT — Check required files exist
# ─────────────────────────────────────────────
print_header "STAGE 1 — Lint & Validate"

test -f app/index.html;   check "app/index.html exists"
test -f app/style.css;    check "app/style.css exists"
test -f app/app.js;       check "app/app.js exists"
test -f Dockerfile;       check "Dockerfile exists"
test -f nginx.conf;       check "nginx.conf exists"

grep -q "<!DOCTYPE html>" app/index.html; check "index.html has DOCTYPE"
grep -q "<title>"         app/index.html; check "index.html has title tag"
grep -q "viewport"        app/index.html; check "index.html has viewport meta"
grep -q "FROM"            Dockerfile;     check "Dockerfile has FROM"
grep -q "EXPOSE"          Dockerfile;     check "Dockerfile has EXPOSE"

# ─────────────────────────────────────────────
# STAGE 2: BUILD — Docker image
# ─────────────────────────────────────────────
print_header "STAGE 2 — Build Docker Image"

echo "  Building image: ${APP_NAME}:${IMAGE_TAG}..."
docker build -t ${APP_NAME}:${IMAGE_TAG} . > /dev/null 2>&1
check "Docker image built successfully"

# ─────────────────────────────────────────────
# STAGE 3: TEST — Run container & smoke test
# ─────────────────────────────────────────────
print_header "STAGE 3 — Test"

# Stop any existing test container
docker stop ${APP_NAME}-test > /dev/null 2>&1
docker rm ${APP_NAME}-test  > /dev/null 2>&1

# Start container
docker run -d --name ${APP_NAME}-test -p ${PORT}:80 ${APP_NAME}:${IMAGE_TAG} > /dev/null 2>&1
check "Container started"

# Wait for nginx to be ready
sleep 2

# Smoke test
curl -sf http://localhost:${PORT} | grep -q "NoteFlow"
check "App is serving correctly (HTTP 200 + content check)"

# Cleanup
docker stop ${APP_NAME}-test > /dev/null 2>&1
docker rm ${APP_NAME}-test   > /dev/null 2>&1
check "Test container cleaned up"

# ─────────────────────────────────────────────
# STAGE 4: DEPLOY — Run production container
# ─────────────────────────────────────────────
print_header "STAGE 4 — Deploy"

# Stop existing production container if running
docker stop ${APP_NAME} > /dev/null 2>&1
docker rm ${APP_NAME}   > /dev/null 2>&1

docker run -d \
  --name ${APP_NAME} \
  -p ${PORT}:80 \
  --restart unless-stopped \
  ${APP_NAME}:${IMAGE_TAG} > /dev/null 2>&1
check "Production container deployed"

# ─────────────────────────────────────────────
# SUMMARY
# ─────────────────────────────────────────────
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  Pipeline Summary: ${GREEN}${PASS} passed${NC} / ${RED}${FAIL} failed${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if [ $FAIL -eq 0 ]; then
  echo -e "\n  ${GREEN}🚀 Pipeline complete! App running at:${NC}"
  echo -e "  ${YELLOW}http://localhost:${PORT}${NC}\n"
  exit 0
else
  echo -e "\n  ${RED}Pipeline failed. Fix the errors above and re-run.${NC}\n"
  exit 1
fi
