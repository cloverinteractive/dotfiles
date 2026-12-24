# Installs the command line tools these dotfiles configure. It only installs programs, configs
# are still linked by ./install (stow) and every tool reads them from ~/.config as usual.
#
#   profile="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/dotfiles"
#
#   nix profile add --profile "$profile" ~/.dotfiles#dotfiles   # install
#   nix profile upgrade --profile "$profile" dotfiles           # rebuild after editing this file or flake.lock
#   nix profile remove --profile "$profile" dotfiles            # uninstall
#
# It goes in its own profile because `nix profile` and `nix-env` can't share one, so the
# default profile keeps working with either. posix-shell/environments adds it to $PATH.
#
# Naming the package (#dotfiles) keeps the profile entry called "dotfiles", without it the
# entry is named after the checkout's directory (".dotfiles").
#
# A flake is a function from its inputs (other flakes, here only nixpkgs) to its outputs (here
# one package per system). flake.lock records the exact nixpkgs commit, so every machine
# builds the same versions until you run `nix flake update`.
{
  description = "Tools configured by these dotfiles";

  # nixpkgs-unstable, the branch Nix's global registry points `nixpkgs` at. It's tested
  # on macOS and Linux, nixos-unstable only gates updates on NixOS tests.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  # `outputs` receives the inputs, resolved to the commits in flake.lock.
  outputs = {nixpkgs, ...}: let
    # Packages have to be built per platform. genAttrs turns the list into
    # { aarch64-darwin = f pkgs; aarch64-linux = f pkgs; ... }, where pkgs is nixpkgs
    # for that platform.
    systems = ["aarch64-darwin" "aarch64-linux" "x86_64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: let
      inherit (pkgs) lib stdenv;

      # nixpkgs builds ncmpcpp without the visualizer, which our config uses. `override`
      # changes the arguments of a package's build function, so this is ncmpcpp built from
      # source with visualizerSupport = true.
      ncmpcpp = pkgs.ncmpcpp.override {visualizerSupport = true;};

      # mopidy only finds extensions on its PYTHONPATH, installing them next to it isn't
      # enough. Collect mopidy-mpd and mopidy-subidy (plus the python packages they depend
      # on) into one site-packages directory, then wrap mopidy so it starts with that
      # directory on PYTHONPATH.
      mopidy = let
        python = pkgs.mopidyPackages.python;
        extensions = pkgs.buildEnv {
          name = "mopidy-extensions";
          paths = lib.closePropagation [pkgs.mopidy-mpd pkgs.mopidy-subidy];
          pathsToLink = ["/${python.sitePackages}"];
        };
      in
        # runCommand builds a package by running a shell script, $out is the result.
        pkgs.runCommand "mopidy-with-extensions" {nativeBuildInputs = [pkgs.makeWrapper];} ''
          makeWrapper ${pkgs.mopidy}/bin/mopidy $out/bin/mopidy \
            --prefix PYTHONPATH : ${extensions}/${python.sitePackages}
        '';

      # buildEnv merges several packages into one, linking their bin/, share/ and so on
      # into a single tree. The profile then holds one entry called "dotfiles" instead of
      # one entry per tool, and upgrading or removing it handles all of them at once.
      dotfiles = pkgs.buildEnv {
        name = "dotfiles";
        paths =
          [
            # Configured in .config, or needed by the installer
            pkgs.ack
            pkgs.cava
            pkgs.git
            pkgs.mpd
            ncmpcpp
            mopidy
            pkgs.postgresql # for psql, .config/pg
            pkgs.ranger
            pkgs.starship
            pkgs.stow
            pkgs.tmux

            # Used by the shell setup (posix-shell)
            pkgs.eza # ls alias
            pkgs.fzf # key bindings and completion
            pkgs.lsof # listening alias, minimal Linux installs don't ship it

            # ranger's previews: images through ueberzugpp, text and image fallbacks
            # through scope.sh
            pkgs.ueberzugpp
            pkgs.bat
            pkgs.chafa

            # Neovim. Plugins stay with lazy.nvim, and LSP servers, linters and formatters
            # with mason, both under ~/.local/share/nvim. Nix only provides the editor and
            # what it shells out to that mason doesn't install. Anything mason can install
            # stays out of this list, mason puts its own bin first on nvim's PATH, so a
            # second copy here would only run outside nvim, at a different version.
            pkgs.neovim
            # The one exception to the mason rule. nvim-treesitter compiles parsers with
            # it, so syntax highlighting keeps working for anyone who never opens mason.
            pkgs.tree-sitter
            pkgs.ripgrep # telescope live_grep
            pkgs.fd # telescope find_files
            pkgs.llmfit # lists the local models that fit the hardware, for avante

            # Everyday tools, no config here depends on them
            pkgs.gtop
            pkgs.htop
            pkgs.tree
            pkgs.viu
            pkgs.wget
            # GNU find and xargs. On macOS they come before the BSD ones on $PATH, so
            # scripts written for BSD find get the GNU flags instead.
            pkgs.findutils
          ]
          ++ lib.optionals stdenv.hostPlatform.isDarwin [
            # Nix built GUI apps can't find the system's OpenGL drivers on Linux
            # distros other than NixOS, so kitty comes from the distro there.
            pkgs.kitty
            # img-clip.nvim pastes images through it on macOS
            pkgs.pngpaste
            # Runs avante's local model. On Linux this package only uses the CPU, GPU
            # support is a separate build per vendor, so ollama is installed by hand there.
            pkgs.ollama
          ];
      };
    in {
      inherit dotfiles;
      # What `nix build`, or `nix profile add` with ~/.dotfiles and no #dotfiles, uses.
      default = dotfiles;
    });

    # `nix fmt` formats nix files with the same formatter nvim's conform uses.
    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
