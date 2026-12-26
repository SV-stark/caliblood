#!/bin/sh
# POSIX installer for caliblood release binaries.
set -eu

version="${CALIBLOOD_VERSION:-latest}"
repo="${CALIBLOOD_REPO:-SV-stark/caliblood}"
install_dir="${CALIBLOOD_INSTALL_DIR:-$HOME/.local/bin}"

usage() {
  cat <<'EOF'
usage: install.sh [options]
  --version VER   Release tag or X.Y.Z (default: latest)
  --repo OWNER/R  GitHub repository (default: SV-stark/caliblood)
  --dir DIR       Install directory (default: $HOME/.local/bin)
  -h, --help      Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --version) [ $# -ge 2 ] || { echo "--version requires a value" >&2; exit 1; }; version=$2; shift 2 ;;
    --repo) [ $# -ge 2 ] || { echo "--repo requires a value" >&2; exit 1; }; repo=$2; shift 2 ;;
    --dir) [ $# -ge 2 ] || { echo "--dir requires a value" >&2; exit 1; }; install_dir=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install.sh: unknown option $1" >&2; usage >&2; exit 1 ;;
  esac
done

case "$(uname -sm)" in
  "Linux x86_64") asset="caliblood-linux-x86_64" ;;
  "Darwin arm64") asset="caliblood-macos-arm64" ;;
  *) echo "install.sh: unsupported platform $(uname -sm); supported: Linux x86_64, macOS arm64" >&2; exit 1 ;;
esac

if [ "$version" = "latest" ]; then
  effective=""
  if command -v curl >/dev/null 2>&1; then
    effective=$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest" || true)
  elif command -v wget >/dev/null 2>&1; then
    effective=$(wget --max-redirect=0 -q -S "https://github.com/$repo/releases/latest" 2>&1 | awk '/^  Location:/ {print $2}' | tr -d '\r' | tail -n 1 || true)
  fi
  case "$effective" in
    */releases/tag/*) version=${effective##*/releases/tag/} ;;
    *) echo "install.sh: could not resolve latest release; pass --version X.Y.Z" >&2; exit 1 ;;
  esac
fi
case "$version" in
  v*) tag=$version ;;
  *) tag="v$version" ;;
esac

base="https://github.com/$repo/releases/download/$tag"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/caliblood-install.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

download() {
  url=$1
  dest=$2
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --connect-timeout 30 --retry 3 -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$dest" "$url"
  else
    echo "install.sh: curl or wget is required" >&2; exit 1
  fi
}

echo "Downloading caliblood $tag ($asset)..."
download "$base/$asset" "$tmp/$asset"
download "$base/SHA256SUMS.txt" "$tmp/SHA256SUMS.txt"

expected=$(awk -v a="$asset" '($2 == a || $2 == "*" a) { print tolower($1); exit }' "$tmp/SHA256SUMS.txt")
[ -n "$expected" ] || { echo "install.sh: SHA256SUMS.txt has no entry for $asset" >&2; exit 1; }
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$tmp/$asset" | awk '{ print tolower($1) }')
else
  actual=$(shasum -a 256 "$tmp/$asset" | awk '{ print tolower($1) }')
fi
[ "$actual" = "$expected" ] || { echo "install.sh: SHA-256 mismatch for $asset (expected $expected, got $actual)" >&2; exit 1; }

mkdir -p "$install_dir"
cp "$tmp/$asset" "$install_dir/caliblood"
chmod +x "$install_dir/caliblood"
echo "Installed: $install_dir/caliblood"
case ":${PATH:-}:" in
  *":$install_dir:"*) ;;
  *) echo "Add it to your PATH: export PATH=\"$install_dir:\$PATH\"" ;;
esac
"$install_dir/caliblood" --version
