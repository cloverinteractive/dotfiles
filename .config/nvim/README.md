# Neovim

The [shell aliases](../posix-shell/aliases) point `vim` to `nvim` when it's installed.

## Requirements

- Neovim 0.12.3 or newer
- `git`, `curl`, `make` and a C compiler, to install and build plugins
- [`tree-sitter`](https://github.com/tree-sitter/tree-sitter) CLI 0.26.1 or newer, to build parsers
- `ripgrep`, for telescope and avante to search files
- `fd`, optional, for the Python virtual environment picker (`,v`)
- `node`, for copilot and the language servers that mason installs from npm
- A [Nerd Font](https://www.nerdfonts.com) for icons

## Plugins

[lazy.nvim](https://github.com/folke/lazy.nvim) installs the plugins the first time nvim starts. `:Lazy update` updates
them and `:Lazy restore` goes back to the versions in `lazy-lock.json`. They are configured in [lua/plugins](lua/plugins).

The leader key is space. `<leader>fk` searches all the keymaps.

### Editing

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Completion from language servers, snippets, paths and the buffer | `<Tab>`, `<S-Tab>` select, `<C-y>` accepts |
| [LuaSnip](https://github.com/L3MON4D3/LuaSnip) | Snippet engine for blink.cmp | |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formats on save | `<leader>f`, `:ConformInfo` |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Runs the linters that are installed | |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Installs parsers for highlighting, indentation and folds, missing ones when a file needs them | `:TSInstall`, `:TSUpdate` |
| [sniprun](https://github.com/michaelb/sniprun) | Runs the current line or selection | `<leader>r` |

### Language servers

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Language server configurations | `gd`, `gr`, `K`, `<leader>rn`, `<leader>ca` |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | Installs language servers, formatters and linters | `:Mason` |
| [lspsaga.nvim](https://github.com/nvimdev/lspsaga.nvim) | Finder, outline, rename and a floating terminal | `<leader>lf`, `<leader>lo`, `<leader>lr`, `<leader>ft` |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | Rust support, needs `rust-analyzer` | `:RustLsp` |
| [venv-selector.nvim](https://github.com/linux-cultist/venv-selector.nvim) | Selects a Python virtual environment | `,v` |

### AI

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [avante.nvim](https://github.com/yetone/avante.nvim) | Chat and edits, see [Avante](#avante) | `<leader>a` |
| [copilot-lsp](https://github.com/copilotlsp-nvim/copilot-lsp) | Suggests your next edit, see [Copilot](#copilot) | `<Tab>` in normal mode |
| [copilot.lua](https://github.com/zbirenbaum/copilot.lua) | Copilot sign in, and avante's copilot provider | `:Copilot auth` |

### Files and sessions

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Finds files, text, buffers, help and keymaps | `<leader>ff`, `fg`, `fb`, `fh`, `fk` |
| [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | Sorter for telescope | |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | File explorer you edit like a buffer | `\\` |
| [persistence.nvim](https://github.com/folke/persistence.nvim) | Saves a session per directory | `<leader>qs` restores it, `<leader>ql` the last one |

### Org and markdown

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [orgmode](https://github.com/nvim-orgmode/orgmode) | Org files, agenda and capture, in `~/orgfiles` | `<leader>o` |
| [org-roam.nvim](https://github.com/chipsenkbeil/org-roam.nvim) | Linked notes, in `~/orgfiles/org_roam_files` | `<leader>n` |
| [org-bullets.nvim](https://github.com/akinsho/org-bullets.nvim) | Replaces org asterisks with symbols | |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Renders markdown in the buffer | `:RenderMarkdown toggle` |
| [img-clip.nvim](https://github.com/HakonHarnes/img-clip.nvim) | Pastes images into documents and avante | `:PasteImage` |

### Interface

| Plugin | Purpose | Keys and commands |
| --- | --- | --- |
| [nightfox.nvim](https://github.com/EdenEast/nightfox.nvim) | Color schemes, see [Themes](#themes) | `<leader>tl`, `<leader>tt` |
| [auto-dark-mode.nvim](https://github.com/f-person/auto-dark-mode.nvim) | Follows the system appearance | |
| [alpha-nvim](https://github.com/goolord/alpha-nvim) | Dashboard when nvim opens without a file | `:Alpha` |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Status line | |
| [lsp-progress.nvim](https://github.com/linrongbin16/lsp-progress.nvim) | Language server status for lualine | |
| [statuscol.nvim](https://github.com/luukvbaal/statuscol.nvim) | Column with diagnostics, git signs, folds and line numbers | |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Marks lines changed in git | `:Gitsigns` |
| [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | Indentation guides | |
| [nvim-colorizer.lua](https://github.com/NvChad/nvim-colorizer.lua) | Shows color codes in their color | `:ColorizerToggle` |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Shows the keys that can follow the ones you pressed | |
| [dressing.nvim](https://github.com/stevearc/dressing.nvim) | Input and select prompts | |

### Dependencies

Installed because other plugins use or list them.

| Plugin | Needed by |
| --- | --- |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | telescope.nvim, avante.nvim |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | Plugins that show file icons |
| [blink.lib](https://github.com/saghen/blink.lib) | blink.cmp |
| [nui.nvim](https://github.com/MunifTanjim/nui.nvim) | avante.nvim |
| [mega.cmdparse](https://github.com/ColinKennedy/mega.cmdparse), [mega.logging](https://github.com/ColinKennedy/mega.logging) | avante.nvim |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | avante.nvim, venv-selector.nvim |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap), [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | venv-selector.nvim, debugging isn't configured |

## Setup

### Themes

nvim follows the system appearance, `nightfox` for dark and `dayfox` for light. `<leader>tl` switches between the two and
`<leader>tt` cycles through every nightfox theme. Change the defaults in `lua/plugins/nightfox/mappings.lua`.

### Language tools

Language servers are enabled in `lua/plugins/lsp/nvim-lspconfig.lua`, formatters in `lua/plugins/conform.lua` and linters
in `lua/plugins/nvim-lint.lua`. None are installed for you, install the ones you need from `:Mason`. Servers that aren't
installed are skipped. To add a server not in the list see `:help lspconfig-all`.

OpenAPI specs in YAML or JSON are detected by their `openapi` or `swagger` version field, and linted by `vacuum`.

### Terminal

`<leader>ft` toggles a floating terminal. `<Esc>` goes to normal mode, from there `<leader>ft` hides the terminal and
what's running in it keeps running.

Press `<Esc>` twice to send it to a program that reads single keys, such as `claude`, `fzf` or an editor. The second one
also goes back to terminal mode.

### Avante

It uses a local model through [ollama](https://ollama.com) when it's available, so no account or API key is needed:

```bash
ollama serve                   # in another terminal, unless ollama already runs in the background
ollama pull qwen2.5-coder:3b
```

Avante loads the first time you press `<leader>a` or run one of its commands. If ollama isn't running or doesn't have
the model by then, it falls back to copilot, which needs a GitHub account with copilot access. If you start ollama
later, restart nvim to use it: `:AvanteSwitchProvider` changes the provider for the session, but not the mode avante
picked when it loaded.

The model is small enough to run without a GPU, but it can't use avante's tools, so with ollama avante answers and
suggests edits instead of working through a task on its own. Only avante uses the local model.

#### Using another model

With more memory or a better GPU you can run a larger model. [llmfit](https://github.com/AlexsJones/llmfit) lists the
ones that fit your hardware:

```bash
llmfit fit --tool-use --limit 10
```

It uses Hugging Face names, look for the matching model in the [ollama library](https://ollama.com/library) and pull it.
`:AvanteModels` switches between the models you pulled until you close nvim. To change the default, edit
`lua/plugins/avante-nvim.lua` and restart nvim:

- `ollama_model`: the name as `ollama list` shows it, including the tag
- `context_window` and `num_ctx`: the context size in tokens, keep both the same. Larger values use more memory
- `disable_tools` and `mode`: if the model can use tools, set them to `false` and `"agentic"` so avante can work through
  a task on its own

Some models that list tool support still write tool calls as plain text, `qwen2.5-coder:3b` is one of them. If you see
JSON in the chat instead of edits, undo the last change.

### Copilot

copilot-lsp only runs for filetypes that have a language server in `lua/plugins/lsp/nvim-lspconfig.lua`, and never for
markdown. It needs `copilot-language-server` from `:Mason` and turns itself off when you aren't signed in. To sign in run
`:Copilot auth signin` and restart nvim. Completion doesn't need copilot.
