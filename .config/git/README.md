# Git

`config` holds the settings shared across machines: aliases, pager, merge and diff tools. It is linked to
`~/.config/git/config`, which git reads as its global config.

## Identity and other personal settings

Your name, email, signing key and anything else specific to you or to a machine don't belong in this file. Put them
in `~/.gitconfig`, which lives outside the dotfiles and is never tracked:

```gitconfig
[user]
	name = Your Name
	email = you@example.com
[init]
	defaultBranch = main
```

Git reads both files and merges them, so you keep everything from `config` and add your identity on top. When a key
is set in both, the value in `~/.gitconfig` wins.

Create `~/.gitconfig` before running any `git config --global` command. Git writes `--global` changes to
`~/.gitconfig` when it exists, and to the tracked `~/.config/git/config` when it doesn't, which would put your
personal settings into the dotfiles.

To see which file each setting comes from:

```bash
git config --list --show-origin
```
