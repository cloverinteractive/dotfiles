# dotfiles

This is a collection of dotfiles that should make your day to day work easier, if you see any errors or wish to contribute feel free to fork, open an issue
or send a pull request.

## Dependencies

We try to keep dependencies to a minimum and let you sort them out yourself, whether you prefer homebrew or your OS package manager the choice is yours
to make, the only three dependecies are:

1. `curl`
1. `git`
1. `node`

## Install

We try to keep installing as  simple as possible by keeping the steps to a minimum and our dotfiles as backward compatible across the couple of OS we use
the most.

### Online installer

You can run the installer using curl:

`curl https://raw.githubusercontent.com/cloverinteractive/dotfiles/master/install | bash`

Check our [developers](#developers) section of this README to learn how to run the installer in a virtual machine.

### Github checkout

You can fork or clone this repository manually and run the installer locally:

```bash
# We like to keep dotfiles somewhere in $HOME but you can clone anywhere you have permission to
git clone https://github.com/cloverinteractive/dotfiles.git ~/.dotfiles

cd ~/.dotfiles
./install -s
```

### Advanced (not recommended)

Since we're using stow to manage the dotfiles under the hood, you can skip the installer and just stow files directly like
this, however depending on your system configuration you will need to set the directory and target manually, we've tried
to make things xdg compliant but cannot guarantee that will be the case if things are stowed manually:

```bash
cd .dotfiles
stow -d .config/bash -t .config
```

When doing this keep in mind that uninstalling can also get tricky and you'll need to remember how you linked your configs.

### Tools through nix (optional)

Nix isn't required, by default the installer only links configs. If you have nix, `--nix` also installs the tools these
dotfiles configure from [flake.nix](flake.nix), into a profile of their own. Run it again to upgrade them after changing
`flake.nix` or `flake.lock`:

```bash
./install -s --nix
```

You can also manage the profile yourself, this needs flakes enabled (the linked `nix.conf` does it):

```bash
profile="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/dotfiles"

nix profile add --profile "$profile" ~/.dotfiles#dotfiles   # install
nix profile upgrade --profile "$profile" dotfiles           # rebuild after changing flake.nix or flake.lock
nix profile remove --profile "$profile" dotfiles            # uninstall
```

* Always pass `--profile`. `nix profile` and `nix-env` can't manage the same profile, and without it `nix profile` uses your
  default one, where you may already have packages installed with `nix-env -iA`.
* The shell config puts the profile's `bin` first in `$PATH` when it exists, so these versions are used over any other
  installed copy. Start a new shell after installing.
* It also exports the profile's path as `$NIX_PROFILE_DOTFILES`, e.g.
  `nix profile upgrade --profile "$NIX_PROFILE_DOTFILES" dotfiles`.
* Nix only sees files tracked by git in a flake, `git add` changes to `flake.nix` before installing or upgrading.
* `nix flake update` moves nixpkgs to its latest commit, commit `flake.lock` so every machine builds the same versions.
* Intel Macs aren't supported, nixpkgs dropped them after 26.05. Install the tools with homebrew there.
* Neovim plugins are still managed by lazy.nvim, and LSP servers, linters and formatters by mason. Nix only provides
  the editor and the tools it calls that mason doesn't install.
* X11 tools (xmonad, i3, dunst, picom) aren't included, install those from your distro.
* Kitty is only included on macOS. It needs OpenGL drivers, which on Linux come from the distro to match your GPU, and
  programs built by nix don't find them outside NixOS. Install it from your distro there, the config is linked either way.

## Uninstall

Run `./uninstall` from your `.dotfiles` directory. It unlinks all the files, and removes the [nix tools](#tools-through-nix-optional)
if you installed them. The checkout stays, delete it yourself if you don't need it anymore.

## Commands that will make this enjoyable

These dotfiles include configuration tweaks for:

* ack
* bash
* cava
* dunst
* git
* i3
* kitty
* mpd
* ncmpcpp
* nvim
* pg (postgresql)
* picom
* ranger
* tmux
* X11
* xmobar
* xmonad

To get most of these dotfiles we recommend installing these packages

## Configuration notes

Some configs need extra setup or have their own conventions, these are documented next to the config itself:

* [git](.config/git/README.md): where to put your identity so it never gets checked in
* [mopidy](.config/mopidy/README.md): stream from Navidrome in ncmpcpp, server and login stay untracked
* [ncmpcpp](.config/ncmpcpp/README.md)
* [nvim](.config/nvim/README.md)
* [posix-shell](.config/posix-shell/README.md): shared bash/zsh aliases, paths and environment
* [xmonad](.config/xmonad/README.md)
* [zsh](.config/zsh/README.md)

## Developers

We try to make development as simple as possible for [ourselves](https://github.com/cloverinteractive/dotfiles/graphs/contributors), therefore we've added
in a `Containerfile` for running our scripts in an OCI container.

If you wish to see how these dotfiles look/feel  without installing them in your system  or you wisht to contribute please consider installing 
[podman](https://podman.io/getting-started/installation) or [docker](https://docs.docker.com/engine/install/) and giving this a try:

```bash
# Podman instructions

podman build . -t dotfiles # Will build a OCI container image this may take a couple of minutes
podman run --rm -it dotfiles # This will put you in the containers command prompt

# Docker instructions

docker build -f Containerfile . -t dotfiles # Will build a OCI image this may take a couple of minutes
docker run --rm -it dotfiles # This will put you in the containers command prompt
```

There's a single `Containerfile` and no `Dockerfile`. Podman picks up `Containerfile` on its own, docker only looks for a
`Dockerfile` by default so it needs `-f Containerfile`. Keeping one file means podman and docker always build the same image,
and it avoids a `Dockerfile` symlink, which breaks on systems where git checks symlinks out as plain files (e.g. Windows
without symlink support).

To also try the [nix tools](#tools-through-nix-optional), build the `dotfiles-nix` target. It's the same image with nix
and the flake's tools on top, ncmpcpp builds from source so the first build takes a while:

```bash
podman build --target dotfiles-nix . -t dotfiles-nix
docker build --target dotfiles-nix -f Containerfile . -t dotfiles-nix
```

Once in the container you'll have your current branch of dotfiles installed, if you need to install anything the test user in the container has `sudo`.
We try to keep the `Containerfile` pretty light, only installing the bare minimum and anything else that's needed and not readily
available in the container's distro package manager; the idea is to not add too many dependencies in order to ensure fast build times.

As you can see podman's CLI is compatible with docker's, we recommend podman over docker for two main reasons:

1. it's daemonless
1. it's rootles

You can install podman and add an alias like `alias docker=podman` and you won't have to build new muscle memory to get started.


### Shells

At the moment we only add files for `bash` and `zsh` to keep things compatible with macs, if you'd like to
start your docker container with zsh just specify it as the run command like so:

```bash
docker run --rm -it dotfiles zsh
```

The same aliases, env vars and, prompt and paths should be set as bash if you'd like to inspect those files
they live under `.config/posix-shell`

## Issues

These dotfiles are still in the works and are not perfect, feel free to advise, fork and send your pull requests.
