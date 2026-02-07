#!/bin/bash
set -euo pipefail
exec > /var/log/runner-setup.log 2>&1

# ---------- Docker ----------
apt-get update
apt-get install -y docker.io
systemctl enable --now docker

# ---------- Runner user ----------
useradd -m -G docker runner

# ---------- AWS CLI ----------
apt-get update
apt-get install -y unzip
curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

# ---------- GitHub Actions runner ----------
RUNNER_DIR=/home/runner/actions-runner
mkdir -p "$RUNNER_DIR"

RUNNER_VERSION=$(curl -s https://api.github.com/repos/actions/runner/releases/latest \
  | grep -oP '"tag_name": "v\K[^"]+')

curl -sL "https://github.com/actions/runner/releases/download/v$${RUNNER_VERSION}/actions-runner-linux-x64-$${RUNNER_VERSION}.tar.gz" \
  | tar xz -C "$RUNNER_DIR"

cd "$RUNNER_DIR"
./bin/installdependencies.sh

chown -R runner:runner /home/runner

# ---------- Register ----------
REG_RESPONSE=$(curl -s -X POST \
  -H "Authorization: token ${github_pat}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${github_repo}/actions/runners/registration-token")

REG_TOKEN=$(echo "$REG_RESPONSE" | grep -oP '"token": "\K[^"]+' || true)

if [ -z "$REG_TOKEN" ]; then
  echo "ERROR: Failed to obtain registration token. Response:" >&2
  echo "$REG_RESPONSE" >&2
  echo "Check that the PAT is valid, not expired, and has Administration:Read+Write scope." >&2
  exit 1
fi

RUNNER_NAME="ec2-$(hostname)-$(curl -s http://169.254.169.254/latest/meta-data/instance-id)"

su - runner -c '\
  cd '"$RUNNER_DIR"' && \
  ./config.sh \
    --url "https://github.com/${github_repo}" \
    --token "'"$REG_TOKEN"'" \
    --name "'"$RUNNER_NAME"'" \
    --labels "self-hosted,linux,x64,docker-heavy" \
    --unattended \
    --replace'

# ---------- Start as service ----------
cd "$RUNNER_DIR"
./svc.sh install runner
./svc.sh start
