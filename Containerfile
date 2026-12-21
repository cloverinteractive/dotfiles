# Test image for the dotfiles, see the Developers section of the README for podman and
# docker build commands.
FROM docker.io/ubuntu:rolling AS dotfiles

ENV DEBIAN_FRONTEND=noninteractive
ENV USER=test

# Base tools, the installer's dependencies (git, stow) and the xmonad build dependencies.
# update and install share a layer so a cached package index is never reused with a new
# package list.
RUN apt-get update \
  && apt-get install -y \
    ack \
    bash \
    bat \
    build-essential \
    ca-certificates \
    curl \
    fzf \
    git \
    haskell-stack \
    jq \
    libx11-dev libxft-dev libxinerama-dev libxrandr-dev libxss-dev \
    lsof \
    starship \
    stow \
    sudo \
    tree-sitter-cli \
    xz-utils \
    zsh \
  && rm -rf /var/lib/apt/lists/*

# Test user with bash and passwordless sudo through a drop-in file. The home starts empty
# (no /etc/skel files) so stow can link .bashrc and friends without conflicts.
RUN useradd -m -k "$(mktemp -d)" -s /bin/bash -G sudo test \
  && echo "test ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/test \
  && chmod 0440 /etc/sudoers.d/test

# Export ZDOTDIR for zsh
RUN echo 'export ZDOTDIR=$HOME/.config/zsh' >> /etc/zsh/zshenv

# Neovim through mise, installed globally so every directory and user sees it
COPY --from=ghcr.io/jdx/mise:2026.10.4 /usr/local/bin/mise /usr/local/bin/mise

ENV MISE_DATA_DIR="/mise"
ENV MISE_CONFIG_DIR="/mise"
ENV MISE_CACHE_DIR="/mise/cache"
ENV PATH="/mise/shims:$PATH"

RUN mise use --global neovim@latest

USER test

WORKDIR /home/test

# Rust toolchain in ~/.cargo, posix-shell/paths adds ~/.cargo/bin so rc files are left alone
RUN curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs \
  | sh -s -- -y --profile minimal --default-toolchain stable --no-modify-path

RUN git clone https://github.com/b3nj5m1n/xdg-ninja.git

COPY --chown=test:test .bashrc .xprofile .stow-local-ignore flake.nix flake.lock install uninstall /home/test/.dotfiles/
COPY --chown=test:test .config /home/test/.dotfiles/.config

WORKDIR /home/test/.dotfiles
RUN ./install -s

WORKDIR /home/test

CMD ["bash"]

# Downloads and builds the flake's tools on their own, for dotfiles-nix below. It only copies
# the flake, so changing any other file reuses this stage from the build cache.
# The build sandbox needs namespaces most container runtimes don't allow, so it's off.
FROM docker.io/nixos/nix:2.35.2 AS nix-tools

COPY flake.nix flake.lock /flake/

RUN nix --extra-experimental-features "nix-command flakes" --option sandbox false \
  build --no-link /flake#dotfiles

# Optional, the same image plus nix and the flake's tools. Build it with --target dotfiles-nix.
# - Only /nix is copied from the stage above: nix itself, its database and its store with the
#   tools already built. This stage is still built on the Ubuntu stage. Owned by the test
#   user it's a single user install, no daemon or root needed.
# - .dotfiles isn't a git checkout here, so nix reads the flake as a plain directory and
#   uncommitted changes are built too.
# - install --nix finds the tools in the store and only adds them to their own profile,
#   posix-shell/environments adds it to $PATH.
FROM dotfiles AS dotfiles-nix

COPY --from=nix-tools --chown=test:test /nix /nix

ENV PATH="/nix/var/nix/profiles/default/bin:$PATH"

RUN NIX_CONFIG="sandbox = false" .dotfiles/install -s --nix

# The last stage is what a build without --target produces, keep it the plain image
FROM dotfiles
