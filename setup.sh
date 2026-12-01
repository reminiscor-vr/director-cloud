#!/usr/bin/env bash
# The cloud environment's setup script: paste it whole into the environment
# settings at claude.ai/code. It runs as root on Ubuntu 24.04 before Claude
# starts, and the cloud keeps the result as a snapshot for about a week when
# it ends within about 5 minutes; the time it took is printed at the end.
#
# It installs, under /opt/reminiscor (the same paths the workspace's
# .claude/settings.json gives the sessions):
#   program/  the reminiscor-director release, through the plugin's own launcher
#   data/     the data folder: ComfyUI (CPU torch; paid models run at the partners), ffmpeg, the prompt skill
#   bin/      the launcher, rclone (Google Drive), tailscale and tailscaled (the pages on your phone)
# Projects are not here: the session pulls them from Drive (bin/drive).
set -euo pipefail

ROOT=/opt/reminiscor
RCLONE_VERSION=v1.76.0
RCLONE_SHA256=b00f00b3266c3764413afe599d3ec316f6f43b3e0ea8a0bc1d186d2133e46df7       # rclone-v1.76.0-linux-amd64.zip
TAILSCALE_VERSION=1.104.7
TAILSCALE_SHA256=e56693ff74a64f2591b7e819c280635a100aae1ddfb0ef058fcd052b7cd8d16c    # tailscale_1.104.7_amd64.tgz
LAUNCHER=https://raw.githubusercontent.com/reminiscor-vr/skills/main/skills/reminiscor-director/scripts/reminiscor-director

export REMINISCOR_DIRECTOR_PROGRAM=$ROOT/program REMINISCOR_DIRECTOR_HOME=$ROOT/data
mkdir -p "$ROOT/bin"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
check() { [ "$(sha256sum "$1" | awk '{print $1}')" = "$2" ] || { echo "error: $1 does not match its pinned sha256" >&2; exit 1; }; }

echo "==> rclone $RCLONE_VERSION"
curl -fsSL "https://downloads.rclone.org/$RCLONE_VERSION/rclone-$RCLONE_VERSION-linux-amd64.zip" -o "$tmp/rclone.zip"
check "$tmp/rclone.zip" "$RCLONE_SHA256"
python3 -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$tmp/rclone.zip" "$tmp"
install -m 755 "$tmp"/rclone-*/rclone "$ROOT/bin/rclone"

echo "==> tailscale $TAILSCALE_VERSION"
curl -fsSL "https://pkgs.tailscale.com/stable/tailscale_${TAILSCALE_VERSION}_amd64.tgz" -o "$tmp/tailscale.tgz"
check "$tmp/tailscale.tgz" "$TAILSCALE_SHA256"
tar -xzf "$tmp/tailscale.tgz" -C "$tmp"
install -m 755 "$tmp/tailscale_${TAILSCALE_VERSION}_amd64/tailscale" "$tmp/tailscale_${TAILSCALE_VERSION}_amd64/tailscaled" "$ROOT/bin/"

echo "==> reminiscor-director: the program, ComfyUI and ffmpeg"
curl -fsSL "$LAUNCHER" -o "$ROOT/bin/reminiscor-director"
chmod 755 "$ROOT/bin/reminiscor-director"
# The launcher installs the release and runs its setup. The licence is not
# accepted here: the creator accepts it in the first session, and Drive
# keeps eula.txt for the next ones.
"$ROOT/bin/reminiscor-director" --help >/dev/null

# The session may run as another user than this script.
chmod -R a+rwX "$ROOT"
echo "==> done in $((SECONDS / 60)) min $((SECONDS % 60)) s (the cloud caches it when under about 5 min)"
