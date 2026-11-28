# Mopidy

Mopidy streams from a [Navidrome](https://www.navidrome.org/) server through its Subsonic API and serves it over the MPD
protocol, so ncmpcpp can browse and play it the same way it does mpd:

```
Navidrome  ──Subsonic──▶  mopidy (Mopidy-Subidy)  ──MPD :6601──▶  ncmpcpp
```

It runs next to mpd rather than replacing it: mpd keeps port 6600 and your local files, mopidy takes 6601 and only
plays from Navidrome.

## Installing

Install `mopidy` with the [Mopidy-MPD](https://github.com/mopidy/mopidy-mpd) and
[Mopidy-Subidy](https://github.com/Prior99/mopidy-subidy) extensions from your package manager, or with pip
(`Mopidy`, `Mopidy-MPD`, `Mopidy-Subidy`).

`mopidy --config ~/.config/mopidy deps` should list both extensions.

### Nix

Installing the extensions next to `mopidy` with nix isn't enough because mopidy wouldn't find them, so wrap mopidy
with both:

```sh
nix-env -iE '_: with import <nixpkgs> {}; let
  python = mopidyPackages.python;
  extensions = buildEnv {
    name = "mopidy-extensions";
    paths = lib.closePropagation [ mopidy-mpd mopidy-subidy ];
    pathsToLink = [ "/${python.sitePackages}" ];
  };
in runCommand "mopidy-with-extensions" { nativeBuildInputs = [ makeWrapper ]; } "
  makeWrapper ${mopidy}/bin/mopidy $out/bin/mopidy --prefix PYTHONPATH : ${extensions}/${python.sitePackages}
"'
```

If plain `mopidy` is already in your profile, the install fails with a conflict on `bin/mopidy`. Remove it first with
`nix-env -e mopidy`, the wrapped one already includes it.

## Server and login

`mopidy.conf` is tracked and holds no personal details. Your server and login go in `~/.config/mopidy/secrets.conf`,
which is gitignored:

```ini
[subidy]
url = https://navidrome.example.com
username = you
password = your-password
```

Mopidy reads every `.conf` file in the directory given to `--config`, so `mopidy --config ~/.config/mopidy` loads both.

## Using it

Once `secrets.conf` exists, new shells start mopidy in the background (see [after](../posix-shell/after)). Then:

```sh
ncmpcpp-navidrome  # ncmpcpp -p 6601
```

Plain `ncmpcpp` still talks to mpd. ncmpcpp's visualizer only works with mpd, it reads mpd's fifo output and mopidy has
none.

If nothing shows up, run `mopidy --config ~/.config/mopidy` in a terminal to see its log.
