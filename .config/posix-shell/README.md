# Shared shell config

Config shared by bash and zsh. [profile](profile) loads these files in order:

| File | What goes in it |
| --- | --- |
| `before` | your own settings, create it if you need it |
| `paths` | `$PATH` changes |
| `environments` | environment variables and version managers |
| `prompt` | [starship](https://starship.rs) |
| `functions` | functions, their names can't have hyphens in POSIX |
| `aliases` | aliases |
| `after` | anything that has to load last, such as fzf and starting mpd |

`before` isn't part of this repo, the other files are, so personal changes to them show up in git.

## $PATH

`~/.local/bin` and `~/bin` go before the system directories, so scripts you put there are found first. Nix and version
managers such as fnm and pyenv can add theirs in front. The [flake's](../../README.md#tools-through-nix-optional) profile
is always first when it's installed.

Relative directories such as `./bin` are never added, so a project you `cd` into can't replace commands like `git` or `ls`.

Change `$PATH` in `paths` using `path_prepend`, it skips directories that are already in `$PATH` so nested shells don't add
duplicates.

### macOS and path_helper

Login shells on macOS run `path_helper` from `/etc/zprofile` (zsh) or `/etc/profile` (bash). It rebuilds `$PATH` with the
directories in `/etc/paths` and `/etc/paths.d/*` first, and moves everything that was already in `$PATH` behind them. Changes
made before it runs, such as in `~/.zshenv`, end up behind the system directories. `paths` loads after it, so its changes
keep their place.

## Testing changes

tmux panes inherit `$PATH` from the tmux server, so they can hide problems a new terminal tab would show. Test from a new
tab, or from an empty environment:

```sh
env -i HOME="$HOME" TERM="$TERM" zsh -l -i
env -i HOME="$HOME" TERM="$TERM" bash -i
```

## Window managers

A window manager started by a display manager may not load these files. If it can't find its config or your binaries, set
the paths in `/etc/profile`:

```sh
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
```

## See what's listening

The `listening` alias shows which programs are listening for TCP connections and on what port:

![listening](listening.png)
