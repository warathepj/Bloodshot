#!/usr/bin/env bash
# Idempotent dev environment for Bloodshot on Linux x86-64.
# Mirrors upstream .github/workflows/check.yml plus docs/setup.md overrides.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

sudo DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::ForceIPv4=true -o Acquire::Retries=3 update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::ForceIPv4=true install -y -qq --no-install-recommends \
  build-essential git curl ca-certificates xz-utils unzip rsync pkg-config \
  clang clang-20 lld zlib1g-dev \
  libfribidi-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev \
  libpng-dev libcairo2-dev libexif-dev libglu1-mesa-dev libicu-dev \
  glslc ffmpeg libavcodec-dev libavformat-dev libavutil-dev libswscale-dev \
  libswresample-dev libavfilter-dev libavdevice-dev \
  libvulkan1 mesa-vulkan-drivers vulkan-tools \
  libwayland-dev libxkbcommon-dev libxcb1-dev libx11-dev \
  fonts-noto-core fonts-dejavu-core fonts-liberation

if [ ! -f "$HOME/.local/opt/wgpu-29/include/webgpu/webgpu.h" ]; then
  mkdir -p "$HOME/.local/opt/wgpu-29"
  curl -fsSL --retry 3 -o /tmp/wgpu-linux-x86_64-release.zip \
    https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
  unzip -q -o /tmp/wgpu-linux-x86_64-release.zip -d "$HOME/.local/opt/wgpu-29"
  rm -f /tmp/wgpu-linux-x86_64-release.zip
fi

if [ ! -d "$ROOT/upstream/bloodshot" ]; then
  echo "upstream/bloodshot is missing; clone it first:" >&2
  echo "  git clone --depth 1 https://github.com/anomalyco/bloodshot.git upstream/bloodshot" >&2
  exit 1
fi

cd "$ROOT/upstream/bloodshot"
./scripts/bloodshot setup
echo "Environment ready."
