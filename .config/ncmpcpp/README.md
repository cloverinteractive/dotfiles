# ncmpcpp

A quick google search will tell you that ncmpcpp is a c++ client for the mpd server, that said
this config files are only of ncmpcpp and not for mpd.

## Looks

The config is mostly an appareance improvement, [here's](http://dotshare.it/dots/1077/) the original
thanks to [bamburuncing](http://dotshare.it/~bamburuncing/).

Here's how it looks for me ( I'm using the Solarized terminal theme colorscheme ).

![playlist](playlist.png)
![visualizer](visualizer.png)
![lyrics](lyrics.png)

## Installing

Homebrew's `ncmpcpp` is built with the visualizer and clock screens, `brew install ncmpcpp` is all you need.
On Linux check `ncmpcpp --version` lists both under "optional screens compiled-in".

### Nix

nixpkgs builds `ncmpcpp` without the visualizer, so the config fails to load with
`invalid value: spectrum` for `visualizer_type`. Install it with the visualizer enabled instead, this builds
ncmpcpp from source:

```sh
nix-env -iE '_: (import <nixpkgs> {}).ncmpcpp.override { visualizerSupport = true; }'
```

`ncmpcpp --version` should list `visualizer` under "optional screens compiled-in" and `fftw` under
"built with support for".

### Visualizer

It's not enough to have visualizer support and `visualizer_data_source` configured, mpd needs a matching
`fifo` `audio_output`. The mpd configs in [.config/mpd](../mpd) define it as `my_fifo` writing to `/tmp/mpd.fifo`,
which is what `visualizer_output_name` and `visualizer_data_source` point to.


## Documentation

The Arch linux [documentation](https://wiki.archlinux.org/index.php/Ncmpcpp), explains in good detail
what ncmpcpp most important configuration options do and other neat things like UI keys.
