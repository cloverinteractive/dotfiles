# dotfiles

Shell, editor, terminal and window manager configs for Linux and macOS, linked into `$HOME` with
[GNU stow](https://www.gnu.org/software/stow/).

## What's configured

| Area | Tools | Documentation |
| --- | --- | --- |
| Shells | bash, zsh | [Shared config](.config/posix-shell/README.md), [zsh setup](.config/zsh/README.md) |
| Editor | nvim | [Requirements, plugins, local AI models](.config/nvim/README.md) |
| Terminal | kitty, tmux | |
| Command line | ack, git, psql, ranger | [Git identity](.config/git/README.md) |
| Music | cava, mopidy, mpd, ncmpcpp | [Mopidy with Navidrome](.config/mopidy/README.md), [ncmpcpp](.config/ncmpcpp/README.md) |
| Desktop (Linux) | dunst, i3, picom, X11, xmobar, xmonad | [Building xmonad](.config/xmonad/README.md) |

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

Always pass `--profile`, `nix profile` can't share your default profile with `nix-env`.

Start a new shell after installing. The profile's `bin` goes first in `$PATH`, so these versions are used over other
installed copies, and its path is exported as `$NIX_PROFILE_DOTFILES`.

`nix flake update` updates the versions in `flake.lock`, commit it so every machine builds the same ones.

Some things aren't included:

| Not included | Why | Install it with |
| --- | --- | --- |
| Anything on Intel Macs | [nixpkgs dropped them](https://nixos.org/manual/nixpkgs/stable/release-notes#x86_64-darwin-26.11) after 26.05 | homebrew |
| kitty on Linux | Can't find the GPU drivers outside NixOS | Your distro |
| ollama on Linux | The default build doesn't use the GPU | [ollama.com](https://ollama.com/download) or your distro |
| X11 tools: dunst, i3, picom, xmobar, xmonad | Left to the distro | Your distro, [xmonad](.config/xmonad/README.md) is built with stack |
| Neovim plugins | Managed by lazy.nvim | Installed when nvim starts |
| Language servers, linters, formatters | Managed by mason | `:Mason` in nvim |

## Uninstall

Run `./uninstall` from your checkout. It unlinks all the files, and removes the [nix tools](#tools-through-nix-optional)
if you installed them. The checkout stays, delete it yourself if you don't need it anymore.

## Contributing

Issues and pull requests are welcome, see [CONTRIBUTING](CONTRIBUTING.md).

## License

[MIT](LICENSE)
