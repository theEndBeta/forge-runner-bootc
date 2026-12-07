#!/usr/bin/bash

ARCH=$(uname -m | sed 's/x86_64/amd64/;s/aarch64/arm64/')
# RUNNER_VERSION=$(curl -X 'GET' https://data.forgejo.org/api/v1/repos/forgejo/runner/releases/latest | jq .name -r | cut -c 2-)
RUNNER_VERSION="13.3.0"
FORGEJO_URL="https://code.forgejo.org/forgejo/runner/releases/download/v${RUNNER_VERSION}/forgejo-runner-${RUNNER_VERSION}-linux-${ARCH}"
GNUPGHOME=/var/run/gnupg
export ARCH RUNNER_VERSION FORGEJO_URL GNUPGHOME
mkdir -p "${GNUPGHOME}"
curl -o forgejo-runner "${FORGEJO_URL}"
chmod +x forgejo-runner
curl -o forgejo-runner.asc "${FORGEJO_URL}.asc"
gpg --keyserver hkps://keys.openpgp.org --recv EB114F5E6C0DC2BCDD183550A4B61A2DC5923710
gpg --verify forgejo-runner.asc forgejo-runner && echo "✓ Verified" || echo "✗ Failed"

# download service file
service_url="https://code.forgejo.org/forgejo/runner/raw/tag/v${RUNNER_VERSION}/contrib/forgejo-runner.service"
curl -o forgejo-runner.service "${service_url}"
