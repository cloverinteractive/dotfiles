# dotfiles

Shell, editor, terminal and window manager configs for Linux and macOS, linked into `$HOME` with
[GNU stow](https://www.gnu.org/software/stow/).

## Dependencies

The installer needs `git` and `stow`, install them with homebrew or your OS package manager. It only links configs, install
the [tools you want to use](#whats-configured) yourself.

## Install

Existing files are never overwritten. If one is in the way the installer stops and lists it, move it away and run it again.

### Online installer

Clones the repo into `~/.dotfiles` and links it:

```bash
curl -fsSL https://raw.githubusercontent.com/cloverinteractive/dotfiles/master/install | bash
```

### GitHub checkout

Clone it anywhere you like and run the installer from there:

```bash
git clone https://github.com/cloverinteractive/dotfiles.git ~/.dotfiles

cd ~/.dotfiles
./install -s -n   # optional, shows what would be linked without changing anything
./install -s
```

`./install --help` lists all the options. To try the dotfiles without touching your system, run them
[in a container](CONTRIBUTING.md#try-your-changes-in-a-container).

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

Run `./uninstall` from your checkout. It unlinks all the files, and removes the [nix tools](#tools-through-nix-optional)
if you installed them. The checkout stays, delete it yourself if you don't need it anymore.

## What's configured

Configs with a link need extra setup or have notes worth reading:

* Shells: bash and [zsh](.config/zsh/README.md), which share their config through [posix-shell](.config/posix-shell/README.md)
* Editor: [nvim](.config/nvim/README.md)
* Terminal: kitty, tmux
* Command line: ack, [git](.config/git/README.md) (set up your identity), psql, ranger
* Music: cava, mpd, [mopidy](.config/mopidy/README.md) (streams from Navidrome), [ncmpcpp](.config/ncmpcpp/README.md)
* Desktop (Linux): dunst, i3, picom, X11, xmobar, [xmonad](.config/xmonad/README.md)

## Contributing

Issues and pull requests are welcome, see [CONTRIBUTING](CONTRIBUTING.md).

## License

[MIT](LICENSE)
