# zsh

`.zshrc` only sets `$SHELL` and loads the config shared with bash from [posix-shell](../posix-shell/README.md). zsh doesn't
follow XDG, so it won't look in `~/.config/zsh` on its own. Pick one of the setups below, they work on Linux and macOS.

zsh reads its startup files in this order:

| File | Read by |
| --- | --- |
| `.zshenv` | every zsh, including scripts |
| `.zprofile` | login shells, new Terminal and iTerm tabs and tmux panes are login shells |
| `.zshrc` | interactive shells |

Each one is read from the system directory first (`/etc` or `/etc/zsh`), then from `$ZDOTDIR`, which defaults to `$HOME`.

## ZDOTDIR

Set `ZDOTDIR` so zsh reads `.zprofile` and `.zshrc` from `~/.config/zsh`. It has to be set before zsh looks for them, so
it can't go in [environments](../posix-shell/environments), which only loads from `.zshrc`. Set it in either:

* `~/.zshenv`, no root needed, zsh always reads it before switching to `$ZDOTDIR`
* the system zshenv, _/etc/zsh/zshenv_ on Debian and Ubuntu (the [Containerfile](../../Containerfile) does it this way)
  or _/etc/zshenv_ on macOS, `man zsh` lists it under FILES

```sh
export ZDOTDIR="$HOME"/.config/zsh
```

zsh stops reading `~/.zprofile` and `~/.zshrc`, so anything specific to your machine has to go in `~/.config/zsh`, which is
part of this repo. There's no `.zprofile` here, so non-interactive login shells (`zsh -l -c`) don't load the config.

## ~/.zshrc and ~/.zprofile

Keeps machine specific setup out of this repo. Neither file is tracked here.

`~/.zshrc` loads the config for interactive shells:

```zsh
if [ -f "$HOME/.config/zsh/.zshrc" ]; then
  . "$HOME/.config/zsh/.zshrc"
fi
```

`~/.zprofile` loads it only for non-interactive login shells (`zsh -l -c`), which editors and launchers use to read `$PATH`
and which never read `~/.zshrc`. Loading it from both files runs everything twice in every new tab.

```zsh
if [[ ! -o interactive ]] && [ -f "$HOME/.config/zsh/.zshrc" ]; then
  . "$HOME/.config/zsh/.zshrc"
fi

# Other login only setup goes here, e.g. eval "$(/usr/local/bin/brew shellenv)"
```

On macOS, set `$PATH` in [paths](../posix-shell/paths) rather than `~/.zshenv`, see
[macOS and path_helper](../posix-shell/README.md#macos-and-path_helper).
