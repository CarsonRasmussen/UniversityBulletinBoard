# Sourced by start.sh and test.sh from the project root.
ruby_prefix="${XDG_DATA_HOME:-$HOME/.local/share}/university-bulletin-board/ruby-$required_ruby"
export PATH="$ruby_prefix/bin:$PATH"
export BUNDLE_PATH="${BUNDLE_PATH:-$PWD/vendor/bundle}"

use_user_bundler() {
  local user_gems
  user_gems="$(ruby -rrubygems -e 'print Gem.user_dir')"
  export PATH="$user_gems/bin:$PATH"
}
