# ncmpcpp

ncmpcpp is a terminal client for mpd, whose own config is in [.config/mpd](../mpd). It can also play from Navidrome
through [mopidy](../mopidy/README.md).

## Looks

Based on [this config](http://dotshare.it/dots/1077/) by [bamburuncing](http://dotshare.it/~bamburuncing/). The
screenshots use the Solarized terminal theme.

![playlist](playlist.png)
![visualizer](visualizer.png)
![lyrics](lyrics.png)

## Installing

Homebrew's `ncmpcpp` is built with the visualizer and clock screens, `brew install ncmpcpp` is all you need.
On Linux check `ncmpcpp --version` lists both under "optional screens compiled-in".

### Nix

nixpkgs builds `ncmpcpp` without the visualizer, so the config fails to load with
`invalid value: spectrum` for `visualizer_type`. The [flake](../../flake.nix) builds it from source with the visualizer
enabled, see [tools through nix](../../README.md#tools-through-nix-optional) to install it.

`ncmpcpp --version` should list `visualizer` under "optional screens compiled-in" and `fftw` under
"built with support for".

### Visualizer

It's not enough to have visualizer support and `visualizer_data_source` configured, mpd needs a matching
`fifo` `audio_output`. The mpd configs in [.config/mpd](../mpd) define it as `my_fifo` writing to `/tmp/mpd.fifo`,
which is what `visualizer_output_name` and `visualizer_data_source` point to.

## Documentation

The [Arch wiki](https://wiki.archlinux.org/title/Ncmpcpp) covers the main options and key bindings.
