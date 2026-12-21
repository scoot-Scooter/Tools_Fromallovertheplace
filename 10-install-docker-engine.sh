#!/usr/bin/env bash
set -Eeuo pipefail

# Purpose:
#   Install Docker Engine + Docker Compose plugin from Docker's official apt repo.
#   Supports Debian/Parrot/Kali using Docker's Debian repo, and Ubuntu/Linux Mint using Docker's Ubuntu repo.
#
# Warning:
#   Adding your user to the docker group grants root-equivalent access to Docker on the host.

log() { printf '\n[*] %s\n' "$*"; }
warn() { printf '\n[!] %s\n' "$*" >&2; }

if [[ $EUID -eq 0 ]]; then
  warn "Run as a normal sudo-capable user, not root."
  exit 1
fi
sudo -v

# shellcheck disable=SC1091
. /etc/os-release
DISTRO_ID="${ID,,}"
CODENAME="${VERSION_CODENAME:-${DEBIAN_CODENAME:-}}"
UBUNTU_CODENAME_VAL="${UBUNTU_CODENAME:-}"

log "Removing conflicting distro packages if present"
sudo apt remove -y docker.io docker-doc docker-compose podman-docker containerd runc || true

log "Installing prerequisites"
sudo apt update
sudo apt install -y ca-certificates curl gnupg
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/$(case "$DISTRO_ID" in ubuntu|linuxmint) echo ubuntu ;; *) echo debian ;; esac)/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

repo_channel=""
repo_suite=""
case "$DISTRO_ID" in
  ubuntu)
    repo_channel="ubuntu"
    repo_suite="$CODENAME"
    ;;
  linuxmint)
    repo_channel="ubuntu"
    repo_suite="$UBUNTU_CODENAME_VAL"
    ;;
  debian|parrot|kali)
    repo_channel="debian"
    repo_suite="$CODENAME"
    ;;
  *)
    if [[ "${ID_LIKE:-}" == *ubuntu* ]]; then
      repo_channel="ubuntu"
      repo_suite="${UBUNTU_CODENAME_VAL:-$CODENAME}"
    else
      repo_channel="debian"
      repo_suite="$CODENAME"
    fi
    ;;
esac

if [[ -z "$repo_suite" ]]; then
  warn "Could not determine a repository suite. Aborting."
  exit 1
fi

log "Configuring Docker apt repository: ${repo_channel} ${repo_suite}"
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/${repo_channel} ${repo_suite} stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

log "Enabling and starting Docker"
sudo systemctl enable --now docker

log "Adding current user to docker group"
sudo groupadd docker 2>/dev/null || true
sudo usermod -aG docker "$USER"

log "Versions"
docker --version || true
docker compose version || true

cat <<'EON'

[+] Docker Engine installed.

IMPORTANT:
  - Log out and back in, or reboot, before using docker without sudo.
  - Until then, use: sudo docker ...

Quick test:
  sudo docker run --rm hello-world

EON
