let
  pkgs = import <nixpkgs> { system = "aarch64-darwin"; };
in
pkgs.mkShell {
  buildInputs = with pkgs; [
    ruby_3_4
    gcc
    gnumake
    pkg-config
    zlib
    openssl
    libyaml
    gmp
    readline
    rustc
    nodejs
    nixd
    postgresql
    nixfmt
  ];

  nativeBuildInputs = [ pkgs.pkg-config ];

  shellHook = ''
    set -e

    # Ensure Apple Silicon native builds
    export ARCHFLAGS="-arch arm64"

    # Suppress RubyGems/Bundler constant warnings
    export RUBYOPT="-W0"

    # Isolate gems
    export GEM_HOME="$PWD/.gem"
    export GEM_PATH="$GEM_HOME"
    export BUNDLE_PATH="$GEM_HOME"
    export BUNDLE_BIN="$GEM_HOME/bin"
    export BUNDLE_DISABLE_SHARED_GEMS=1
    export PATH="$BUNDLE_BIN:$PATH"

    # Disable documentation generation
    mkdir -p "$PWD/.gem"
    echo "gem: --no-document" > "$PWD/.gem/gemrc"
    export GEMRC="$PWD/.gem/gemrc"

    echo "Ruby version: $(ruby --version)"
    if [ -f Gemfile ]; then
      echo "Rails version: $(bundle exec rails --version 2>/dev/null || echo 'not in Gemfile')"
    else
      echo "Rails version: $(command -v rails >/dev/null 2>&1 && rails --version || echo 'Gemfile not found')"
    fi
  '';
}
