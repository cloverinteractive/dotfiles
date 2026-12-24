# Xmonad

Builds with [stack](https://docs.haskellstack.org) from the xmonad and xmonad-contrib sources, which
[stack.yaml](stack.yaml) expects next to it. You also need xmobar, and on Debian or Ubuntu these libraries:

```bash
sudo apt-get install libx11-dev libxft-dev libxinerama-dev libxrandr-dev libxss-dev
```

Fetch the versions CI builds with, then install:

```bash
cd ~/.config/xmonad
git clone --branch v0.18.0 https://github.com/xmonad/xmonad
git clone --branch v0.18.1 https://github.com/xmonad/xmonad-contrib
stack install --allow-newer
```

To list xmonad in your display manager (e.g. GDM), add `/usr/share/xsessions/xmonad.desktop`:

```ini
[Desktop Entry]
Name=Xmonad
Type=XSession
Comment=Xmonad tiling window manager
Exec=/path/to/your/xmonad-binary
```

It should look similar to this:

![xmonad](desktop.png)

## hls

The Haskell language server needs a UTF-8 locale. If you don't set `LANG` globally, open nvim with
`env LANG=C.UTF-8 nvim`.
