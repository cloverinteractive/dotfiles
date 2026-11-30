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

-- Servers without a filetype restriction, they must not trigger the blink.cmp loader
local all_filetype_servers = { "copilot_ls" } -- from copilot-lsp

-- Filetypes with an LSP client that is not started through vim.lsp.enable()
local extra_filetypes = { "rust" } -- rustaceanvim

--- Load blink.cmp right before a server starts, only for filetypes that have one.
--- blink's plugin/blink-cmp.lua sets the completion capabilities on vim.lsp.config("*")
--- when it loads. This autocmd must be created before the first vim.lsp.enable() call
--- anywhere in the config, so it runs before the LSP start autocmd.
local function load_blink_for_lsp_filetypes()
    local filetypes = {}
    for _, name in ipairs(servers) do
        vim.list_extend(filetypes, vim.lsp.config[name].filetypes or {})
    end
    vim.list_extend(filetypes, extra_filetypes)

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
        load_blink_for_lsp_filetypes()
        vim.lsp.enable(servers)
        vim.lsp.enable(all_filetype_servers)
    end,
}
