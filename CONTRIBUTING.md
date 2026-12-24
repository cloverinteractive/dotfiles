# Contributing

Issues and pull requests are welcome. Fork the repo, branch from `master` and open a pull request against it.

## Try your changes in a container

The [Containerfile](Containerfile) builds an Ubuntu image with your checkout installed, uncommitted changes included:

```bash
# Podman
podman build . -t dotfiles
podman run --rm -it dotfiles      # bash
podman run --rm -it dotfiles zsh

# Docker, it doesn't look for a Containerfile on its own
docker build -f Containerfile . -t dotfiles
docker run --rm -it dotfiles
```

The `test` user has passwordless `sudo` if you need to install anything else. Keep the image light, only add what the
configs need.

To include the optional [nix tools](README.md#tools-through-nix-optional), add `--target dotfiles-nix` to the build. The
first build takes a while.

## Try them on your machine

```bash
./install -s -n   # show what would be linked, changes nothing
./install -s      # link this checkout
```

## Checks

[CI](.github/workflows/ci.yml) runs on every push and pull request. These are the checks you're most likely to need
locally, run them from the root of the repo:

```bash
shellcheck -x install uninstall .bashrc .xprofile .config/posix-shell/{profile,paths,environments,prompt,functions,aliases,after}
stylua --check .config/nvim
gitleaks git --redact .

# Loads every nvim plugin and fails on errors, it tests the config linked in ~/.config/nvim
(cd .config/nvim && nvim --headless init.lua -c "luafile ../../.github/scripts/nvim-check.lua")
```

CI also:

* Parses the bash, zsh, git, tmux and i3 configs
* Checks the workflows, and the links between the docs
* Installs, loads the shell config and uninstalls, on Linux and macOS
* Builds xmonad

## Conventions

* `install` and `uninstall` have to work with the bash 3.2 that macOS ships.
* Shell config is shared by bash and zsh and has to be POSIX, see [posix-shell](.config/posix-shell/README.md) for which
  file to change.
* New nvim plugins need a row in the [nvim README](.config/nvim/README.md), CI checks it.
* Files that differ per OS end in `.linux` or `.darwin`. The installer copies the right one without the suffix, add that
  copy to a `.gitignore`.
* New files in the root of the repo get linked into `$HOME`. If yours shouldn't be, add it to `.stow-local-ignore`.
* Never commit names, emails, logins or keys. Keep them in untracked files, like [git](.config/git/README.md) and
  [mopidy](.config/mopidy/README.md) do.
* Nix stays optional, everything has to work without it.
* Setup notes go in a `README.md` next to the config.

Contributions are released under the [MIT license](LICENSE).
