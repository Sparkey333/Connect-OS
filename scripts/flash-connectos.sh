#!/usr/bin/env bash
# Flash ConnectOS to a removable microSD using Raspberry Pi Imager CLI.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMG_DIR="$ROOT/images"
WORK="$ROOT/.flash-work"
IMAGER="/Applications/Raspberry Pi Imager.app/Contents/MacOS/rpi-imager"
IMG_NAME="2026-06-18-raspios-trixie-arm64.img.xz"
IMG_URL="https://downloads.raspberrypi.com/raspios_arm64/images/raspios_arm64-2026-06-19/${IMG_NAME}"
SHA_URL="${IMG_URL}.sha256"

mkdir -p "$IMG_DIR" "$WORK"

die() { echo "ERROR: $*" >&2; exit 1; }
info() { echo "==> $*"; }

[[ -x "$IMAGER" ]] || die "Install Imager from https://www.raspberrypi.com/software/"

find_sd() {
  local disk info rem proto size name whole
  for disk in $(diskutil list | awk '/^\/dev\/disk[0-9]+ / {print $1}'); do
    info="$(diskutil info "$disk" 2>/dev/null || true)"
    [[ -z "$info" ]] && continue
    echo "$info" | grep -q "Disk Image" && continue
    whole="$(echo "$info" | awk -F': *' '/Whole:/{print $2}')"
    [[ "$whole" != "Yes" ]] && continue
    echo "$info" | grep -qi "APPLE SSD" && continue
    rem="$(echo "$info" | awk -F': *' '/Removable Media:/{print $2}')"
    proto="$(echo "$info" | awk -F': *' '/Protocol:/{print $2}')"
    size="$(echo "$info" | awk -F': *' '/Disk Size:/{print $2}' | head -1)"
    name="$(echo "$info" | awk -F': *' '/Device \/ Media Name:/{print $2}')"
    if [[ "$rem" == "Removable" ]] || [[ "$proto" == *"USB"* ]] || [[ "$proto" == *"Secure Digital"* ]] || [[ "$proto" == *"Card"* ]]; then
      echo "$disk|$name|$proto|$size"
    fi
  done
}

wait_for_sd() {
  info "Waiting for microSD..."
  for _ in $(seq 1 90); do
    line="$(find_sd | head -1 || true)"
    if [[ -n "$line" ]]; then echo "$line"; return 0; fi
    sleep 2
  done
  return 1
}

download_image() {
  local img="$IMG_DIR/$IMG_NAME" shafile="$IMG_DIR/${IMG_NAME}.sha256"
  if [[ ! -f "$img" ]]; then
    info "Downloading $IMG_NAME…"
    curl -L --fail --progress-bar -o "$img.partial" "$IMG_URL"
    mv "$img.partial" "$img"
  fi
  [[ -f "$shafile" ]] || curl -fsSL -o "$shafile" "$SHA_URL"
  info "Verifying SHA256…"
  (cd "$IMG_DIR" && shasum -a 256 -c "$(basename "$shafile")")
}

build_cloudinit() {
  local user="${CONNECTOS_USER:-ansom}"
  local host="${CONNECTOS_HOSTNAME:-connectos}"
  local pubkey_file="${CONNECTOS_SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}"
  local pass="${CONNECTOS_PASSWORD:-connectos-boot}"
  [[ -f "$pubkey_file" ]] || die "SSH pubkey missing: $pubkey_file"
  [[ -f "$ROOT/cloudinit/wifi.env" ]] && source "$ROOT/cloudinit/wifi.env"
  local pubkey hash
  pubkey="$(tr -d '\n' < "$pubkey_file")"
  hash="$(openssl passwd -6 "$pass")"
  sed \
    -e "s|REPLACE_PASSWD_HASH|$hash|g" \
    -e "s|REPLACE_SSH_PUBKEY|$pubkey|g" \
    -e "s|^hostname: .*|hostname: $host|g" \
    -e "s|name: ansom|name: $user|g" \
    -e "s|sudo -u ansom|sudo -u $user|g" \
    -e "s|SSH as ansom@|SSH as ${user}@|g" \
    "$ROOT/cloudinit/user-data.template" > "$WORK/user-data"
  cat > "$WORK/network-config" <<EOF
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    eth0:
      dhcp4: true
      optional: true
EOF
  if [[ -n "${CONNECTOS_WIFI_SSID:-}" && -n "${CONNECTOS_WIFI_PASS:-}" ]]; then
    cat >> "$WORK/network-config" <<EOF
  wifis:
    wlan0:
      dhcp4: true
      regulatory-domain: "${CONNECTOS_WIFI_COUNTRY:-US}"
      access-points:
        "${CONNECTOS_WIFI_SSID}":
          password: "${CONNECTOS_WIFI_PASS}"
      optional: true
EOF
  fi
  cp "$ROOT/cloudinit/meta-data" "$WORK/meta-data"
}

flash() {
  local dst="$1"
  diskutil unmountDisk force "$dst" || true
  local raw="${dst/disk/rdisk}"
  info "Writing to $dst (erases card)…"
  sudo "$IMAGER" --cli \
    --cloudinit-userdata "$WORK/user-data" \
    --cloudinit-networkconfig "$WORK/network-config" \
    "$IMG_DIR/$IMG_NAME" "$raw"
  info "Done. Boot Pi with Ethernet + 27W PSU, then: ssh ${CONNECTOS_USER:-ansom}@${CONNECTOS_HOSTNAME:-connectos}.local"
}

main() {
  download_image
  build_cloudinit
  local line disk
  if [[ -n "${CONNECTOS_DISK:-}" ]]; then
    disk="$CONNECTOS_DISK"
  else
    line="$(wait_for_sd)" || die "No microSD detected. Reseat reader, confirm Disk Utility, re-run."
    disk="${line%%|*}"
    info "Found $line"
  fi
  [[ "$disk" == "/dev/disk0" ]] && die "Refusing disk0"
  echo "Erasing $disk in 5s — Ctrl-C to abort"
  sleep 5
  flash "$disk"
}

main "$@"
