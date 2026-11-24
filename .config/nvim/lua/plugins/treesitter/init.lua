-- Highlighting, folds and indent are enabled per buffer in ./settings.lua
return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")

        ts.setup({})

        -- No-op for parsers that are already installed
        ts.install({
            "bash",
            "c",
            "embedded_template",
            "html",
            "haskell",
            "lua",
            "markdown",
            "markdown_inline",
            "prisma",
            "python",
            "regex",
            "rust",
            "sql",
            "typescript",
            "tsx",
            "vim",
        })

        require("plugins.treesitter.settings")
    end,
}
