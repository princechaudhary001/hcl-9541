#!/usr/bin/env bash
set -euo pipefail

# AWS EC2 bootstrap & deploy script for HRMS Microservices
# Supports Amazon Linux 2023 and Ubuntu 22.04 / 24.04

REPO_URL="${REPO_URL:-https://github.com/princechaudhary001/hcl-9541.git}"
APP_DIR="${APP_DIR:-$HOME/hcl-9541}"

echo "=== 1. Checking swap memory ==="
TOTAL_RAM_MB=$(awk '/MemTotal/ {printf "%d", $2/1024}' /proc/meminfo)
if [ "$TOTAL_RAM_MB" -lt 2500 ] && [ ! -f /swapfile ]; then
  echo "Detected ${TOTAL_RAM_MB}MB RAM; creating 2GB swapfile for builds and runtime stability..."
  sudo fallocate -l 2G /swapfile || sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

echo "=== 2. Installing Docker & Git ==="
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y git ca-certificates curl
  if ! command -v docker >/dev/null 2>&1; then
    curl -fsSL https://get.docker.com | sudo sh
  fi
  sudo apt-get install -y docker-compose-plugin || true
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf update -y
  sudo dnf install -y git docker
  sudo systemctl enable --now docker
  if ! docker compose version >/dev/null 2>&1; then
    sudo mkdir -p /usr/local/lib/docker/cli-plugins
    ARCH=$(uname -m)
    sudo curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-${ARCH}" \
      -o /usr/local/lib/docker/cli-plugins/docker-compose
    sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
  fi
else
  echo "Unsupported OS package manager. Install git, docker, and docker compose plugin manually."
  exit 1
fi

sudo systemctl enable --now docker
sudo usermod -aG docker "$USER" || true

echo "=== 3. Cloning or updating repository ==="
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$APP_DIR"
fi

cd "$APP_DIR/hrms-microservices"

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example. Update MYSQL_ROOT_PASSWORD in $APP_DIR/hrms-microservices/.env for production."
fi

echo "=== 4. Building services sequentially (low-memory safe) ==="
for svc in eureka-server attendance-service payroll-service api-gateway frontend; do
  sudo docker compose build "$svc"
done

echo "=== 5. Starting stack ==="
sudo docker compose up -d
sudo docker compose ps

echo ""
echo "Deployment complete!"
echo "Open http://<EC2-PUBLIC-IP>/ in your browser (ensure EC2 Security Group allows inbound TCP 80)."
