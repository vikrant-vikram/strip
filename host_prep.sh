#!/usr/bin/env bash
# STRIX — one-time host preparation (run with sudo). No application source needed.
# Prepares KVM, binderfs, ptrace, Docker, and builds the ARM-translation Redroid
# device image that STRIX launches. Safe to re-run.
set -euo pipefail
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
ANDROID_VERSION="${ANDROID_VERSION:-11.0.0}"
TRANSLATION="${TRANSLATION:-ndk}"
IMG="redroid/redroid:${ANDROID_VERSION}_${TRANSLATION}"

echo "==> [1/5] CPU virtualization"
grep -Eq 'vmx|svm' /proc/cpuinfo || { echo "Enable virtualization (VT-x/AMD-V) in BIOS."; exit 1; }

echo "==> [2/5] binderfs"
$SUDO modprobe binder_linux 2>/dev/null || true
if grep -qw binder /proc/filesystems; then
  $SUDO mkdir -p /dev/binderfs
  $SUDO mountpoint -q /dev/binderfs || $SUDO mount -t binder binder /dev/binderfs
  grep -q /dev/binderfs /etc/fstab || echo 'binder /dev/binderfs binder nofail 0 0' | $SUDO tee -a /etc/fstab >/dev/null
else
  echo "binderfs unavailable — install: linux-modules-extra-\$(uname -r)"; exit 1
fi

echo "==> [3/5] ptrace (for frida instrumentation)"
$SUDO sysctl -w kernel.yama.ptrace_scope=0 >/dev/null || true
echo 'kernel.yama.ptrace_scope=0' | $SUDO tee /etc/sysctl.d/10-strix.conf >/dev/null

echo "==> [4/5] Docker"
command -v docker >/dev/null 2>&1 || { curl -fsSL https://get.docker.com | $SUDO sh; }
$SUDO systemctl enable --now docker 2>/dev/null || true

echo "==> [5/5] ARM Redroid device image ($IMG)"
if ! docker image inspect "$IMG" >/dev/null 2>&1; then
  $SUDO apt-get update -y && $SUDO apt-get install -y git python3-pip unzip lzip
  [ -d /opt/redroid-script ] || $SUDO git clone https://github.com/ayasa520/redroid-script.git /opt/redroid-script
  ( cd /opt/redroid-script
    $SUDO python3 -m pip install -q -r requirements.txt 2>/dev/null || $SUDO python3 -m pip install -q requests tqdm
    $SUDO python3 redroid.py -a "$ANDROID_VERSION" -n )
fi
docker image inspect "$IMG" >/dev/null 2>&1 && echo "   image ready: $IMG"

echo
echo "Host ready. Next:"
echo "  docker load -i strix_*.tar.gz"
echo "  docker compose up -d"
echo "  open http://<this-host-ip>:8000/"
