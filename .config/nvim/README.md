# Neovim

The [shell aliases](../posix-shell/aliases) point `vim` to `nvim` when it's installed.

## Requirements

- Neovim 0.12.3 or newer
- `git`, `curl`, `make` and a C compiler, to install and build plugins
- [`tree-sitter`](https://github.com/tree-sitter/tree-sitter) CLI 0.26.1 or newer, to build parsers
- `ripgrep` for live grep, `fd` is optional
- `node`, for copilot and the language servers that mason installs from npm
- A [Nerd Font](https://www.nerdfonts.com) for icons

## Plugins

These are the ones worth knowing about, each has its own file in [lua/plugins](lua/plugins). The leader key is space.

### Lazy

Plugin manager, it installs everything the first time nvim starts. `:Lazy update` updates the plugins and
`:Lazy restore` goes back to the versions in `lazy-lock.json`.

### Nightfox

Color schemes. nvim follows the system appearance, `nightfox` for dark and `dayfox` for light. `<leader>tl` switches
between the two and `<leader>tt` cycles through every [nightfox](https://github.com/EdenEast/nightfox.nvim) theme.
Change the defaults in `lua/plugins/nightfox/mappings.lua`.

### LSP and Mason

Language servers are enabled in `lua/plugins/lsp/nvim-lspconfig.lua` but not installed for you. Install the ones you
need, along with formatters and linters, from `:Mason`. To add a server not in the list see `:help lspconfig-all`.

### Conform and nvim-lint

Conform formats on save, or with `<leader>f`. nvim-lint skips linters that aren't installed.

### Treesitter

Syntax highlighting, indentation and folds. Missing parsers are installed when you open a file that needs one.

### Oil

File explorer you edit like a buffer, `\\` opens it.

### Avante

AI chat and edits. It uses a local model through [ollama](https://ollama.com) when it's available, so no account or
API key is needed:

```bash
ollama pull qwen2.5-coder:3b
```

Avante loads the first time you press `<leader>a` or run one of its commands. If ollama isn't running or doesn't have
the model by then, it falls back to copilot, which needs a GitHub account with copilot access. If you start ollama
later, restart nvim to use it: `:AvanteSwitchProvider` changes the provider for the session, but not the mode avante
picked when it loaded.

The model is small enough to run without a GPU, but it can't use avante's tools, so with ollama avante answers and
suggests edits instead of working through a task on its own. To use another model change `ollama_model` in
`lua/plugins/avante-nvim.lua`.

Only avante uses the local model.

### Blink and copilot

Blink completes from language servers, snippets, paths and the buffer, it doesn't need copilot.

copilot-lsp suggests your next edit, `<Tab>` in normal mode accepts it. It only runs for filetypes that have a language
server in `lua/plugins/lsp/nvim-lspconfig.lua`, and never for markdown. It needs `copilot-language-server` from `:Mason`
and turns itself off when you aren't signed in. To sign in run `:Copilot auth signin` and restart nvim.

### Telescope

Fuzzy finder: `<leader>ff` files, `<leader>fg` live grep, `<leader>fb` buffers, `<leader>fh` help and `<leader>fk`
keymaps.
