#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
project_root="$PWD"
required_ruby="$(tr -d '\r\n' < .ruby-version)"
required_ruby="${required_ruby#ruby-}"
bundler_version="$(awk '/^BUNDLED WITH/ { getline; print $1 }' Gemfile.lock | tr -d '\r')"
[[ "$bundler_version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Missing Bundler version in Gemfile.lock" >&2; exit 1; }

install_packages() {
  local package
  local -a missing=() elevate=()
  for package in build-essential curl ca-certificates git autoconf bison pkg-config \
    libssl-dev libyaml-dev zlib1g-dev libreadline-dev libffi-dev libgmp-dev \
    libsqlite3-dev sqlite3 libvips-dev; do
    if [[ "$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null)" != installed ]]; then
      missing+=("$package")
    fi
  done
  if (( ${#missing[@]} )); then
    if (( EUID != 0 )); then elevate=(sudo); fi
    "${elevate[@]}" apt-get update --error-on=any
    "${elevate[@]}" apt-get install -y --no-install-recommends "${missing[@]}"
  fi
}

has_required_ruby() {
  command -v ruby >/dev/null && [[ "$(ruby -e 'print RUBY_VERSION')" == "$required_ruby" ]]
}

build_ruby() (
  archive="ruby-$required_ruby.tar.gz"
  checksum="$project_root/script/ruby-$required_ruby.sha256"
  test -f "$checksum" || { echo "Missing $checksum" >&2; exit 1; }
  build_dir="$(mktemp -d)"
  trap 'rm -rf -- "$build_dir"' EXIT
  cd "$build_dir"
  echo "Building Ruby $required_ruby in $ruby_prefix..."
  curl -fsSL --retry 3 "https://cache.ruby-lang.org/pub/ruby/${required_ruby%.*}/$archive" -o "$archive"
  sha256sum -c "$checksum"
  tar -xzf "$archive"
  cd "ruby-$required_ruby"
  ./configure --prefix="$ruby_prefix" --disable-install-doc --disable-yjit
  jobs="$(nproc)"
  if (( jobs > 8 )); then jobs=8; fi
  make -j"$jobs"
  make install
)

if [[ -f /etc/os-release ]] && grep -qx 'ID=ubuntu' /etc/os-release; then
  install_packages
  source script/ubuntu-ruby.sh
  if ! has_required_ruby; then build_ruby; hash -r; fi
  if ! has_required_ruby; then echo "Ruby $required_ruby installation failed." >&2; exit 1; fi
  use_user_bundler
  if ! gem list --installed --exact bundler --version "$bundler_version" >/dev/null; then
    gem install bundler --version "$bundler_version" --user-install --no-document
  fi
else
  if ! has_required_ruby; then echo "Install Ruby $required_ruby with Devkit and restart Git Bash." >&2; exit 1; fi
  if ! command -v bundle >/dev/null || ! gem list --installed --exact bundler --version "$bundler_version" >/dev/null; then
    echo "Run: gem install bundler -v $bundler_version" >&2
    exit 1
  fi
fi

bundler=(bundle "_${bundler_version}_")
export BUNDLE_FROZEN=true
if ! "${bundler[@]}" check; then
  "${bundler[@]}" install
fi
echo "Preparing database..."
"${bundler[@]}" exec rails db:prepare

PORT="${PORT:-3000}"
export APP_PORT="${APP_PORT:-$PORT}"
echo "Open http://localhost:$PORT"
exec "${bundler[@]}" exec rails server -b 127.0.0.1 -p "$PORT"
