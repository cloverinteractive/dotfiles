local servers = {
    "bashls",
    "dockerls",
    "hls",
    "lua_ls",
    "nil_ls",
    "prismals",
    "purescriptls",
    "pyright",
    "tailwindcss",
    "ts_ls",
    "vacuum",
}

-- Filetypes with an LSP client that is not started through vim.lsp.enable()
local extra_filetypes = { "rust" } -- rustaceanvim

-- Prose that tailwindcss lists as its filetypes, copilot_ls stays out of it
local prose_filetypes = { "markdown", "mdx" }

--- Filetypes that have a language server
---@return string[]
local function lsp_filetypes()
    local filetypes = vim.list_extend({}, extra_filetypes)
    for _, name in ipairs(servers) do
        vim.list_extend(filetypes, vim.lsp.config[name].filetypes or {})
    end
    return filetypes
end

--- Enable copilot_ls (from copilot-lsp) only for code. On its own it attaches to every
--- buffer, and sends notes, commit messages and secrets to copilot.
---@param filetypes string[]
local function enable_copilot(filetypes)
    vim.lsp.config("copilot_ls", {
        filetypes = vim.tbl_filter(function(filetype)
            return not vim.tbl_contains(prose_filetypes, filetype)
        end, filetypes),
    })
    vim.lsp.enable("copilot_ls")
end

--- Load blink.cmp right before a server starts, only for filetypes that have one.
--- blink's plugin/blink-cmp.lua sets the completion capabilities on vim.lsp.config("*")
--- when it loads. This autocmd must be created before the first vim.lsp.enable() call
--- anywhere in the config, so it runs before the LSP start autocmd.
---@param filetypes string[]
local function load_blink_for(filetypes)
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserLoadBlink", { clear = true }),
        pattern = filetypes,
        once = true,
        callback = function()
            require("lazy").load({ plugins = { "blink.cmp" } })
        end,
    })
end

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "mason-org/mason.nvim",
        "nvimdev/lspsaga.nvim",
    },
    config = function()
        local filetypes = lsp_filetypes()

        load_blink_for(filetypes)
        vim.lsp.enable(servers)
        enable_copilot(filetypes)
    end,
}
