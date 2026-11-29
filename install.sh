#!/bin/sh
# Install or update wfly (macOS / Linux). Needs Docker Desktop (or Docker Engine with the compose plugin) running.
#   curl -fsSL https://raw.githubusercontent.com/mkaanerkoc/wfly/main/install.sh | sh
# Installs into ~/wfly (override with WFLY_DIR). Running it again updates wfly; your data volume stays.
set -eu
REPO="mkaanerkoc/wfly"
BASE="https://github.com/$REPO/releases/latest/download"
DIR="${WFLY_DIR:-$HOME/wfly}"

say() { printf '\033[1m%s\033[0m\n' "$*"; }
die() { printf 'wfly install: %s\n' "$*" >&2; exit 1; }

case "$(uname -m)" in
  arm64|aarch64) ARCH=arm64 ;;
  x86_64|amd64) ARCH=amd64 ;;
  *) die "unsupported processor $(uname -m): wfly images exist for amd64 and arm64" ;;
esac
command -v docker >/dev/null 2>&1 || die "Docker isn't installed: get Docker Desktop from https://www.docker.com/products/docker-desktop/"
docker info >/dev/null 2>&1 || die "Docker isn't running: start Docker Desktop, wait until it says it is running, then run this again"
docker compose version >/dev/null 2>&1 || die "'docker compose' is missing: update Docker Desktop (or install the compose plugin)"

mkdir -p "$DIR"
cd "$DIR"
IMG="wfly-image-$ARCH.tar.gz"
say "Downloading the wfly image for $ARCH…"
curl -fL --progress-bar -o "$IMG" "$BASE/$IMG"
curl -fsSL -o SHA256SUMS "$BASE/SHA256SUMS"
WANT=$(grep " $IMG\$" SHA256SUMS | cut -d' ' -f1)
if command -v sha256sum >/dev/null 2>&1; then GOT=$(sha256sum "$IMG" | cut -d' ' -f1); else GOT=$(shasum -a 256 "$IMG" | cut -d' ' -f1); fi
[ -n "$WANT" ] && [ "$WANT" = "$GOT" ] || { rm -f "$IMG"; die "checksum mismatch: the download is damaged, run the command again"; }
# keep a compose.yml you have edited (for example for phone access)
[ -f compose.yml ] || curl -fsSL -o compose.yml "$BASE/compose.yml"

say "Loading it into Docker…"
docker load -i "$IMG"
rm -f "$IMG"
say "Starting wfly…"
docker compose up -d

say "wfly is running: open http://localhost:8095"
echo "Files: $DIR   (stop: cd \"$DIR\" && docker compose stop)"
case "$(uname -s)" in Darwin) open http://localhost:8095 2>/dev/null || true ;; esac
