# Test image for the dotfiles, see the Developers section of the README for podman and
# docker build commands.
FROM docker.io/ubuntu:rolling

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

COPY --chown=test:test .bashrc .xprofile .stow-local-ignore install /home/test/.dotfiles/
COPY --chown=test:test .config /home/test/.dotfiles/.config

WORKDIR /home/test/.dotfiles
RUN ./install -s

WORKDIR /home/test

CMD ["bash"]
