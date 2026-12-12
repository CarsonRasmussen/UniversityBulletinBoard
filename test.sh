#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
export RAILS_ENV=test
if [[ -f /etc/os-release ]] && grep -qx 'ID=ubuntu' /etc/os-release; then
  required_ruby="$(tr -d '\r\n' < .ruby-version)"
  required_ruby="${required_ruby#ruby-}"
  source script/ubuntu-ruby.sh
  use_user_bundler
fi

echo "Preparing the test database..."
bundle exec rails db:prepare

echo "Running Rails tests..."
bundle exec rails test

echo "Running Rails browser tests..."
bundle exec rails test:system

echo "Running Python deployment tests..."
if command -v python3 >/dev/null && python3 -c 'import sys; sys.exit(sys.version_info < (3, 12))' 2>/dev/null; then
  python_cmd=python3
else
  python_cmd=python
fi
"$python_cmd" -m unittest discover -s test -p deployment_test.py -v

echo "All tests passed!"
