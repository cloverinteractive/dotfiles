return {
    "linux-cultist/venv-selector.nvim",
    dependencies = {
        "neovim/nvim-lspconfig",
        "nvim-telescope/telescope.nvim",
        "mfussenegger/nvim-dap",
        "mfussenegger/nvim-dap-python", -- optional
        "ibhagwan/fzf-lua", -- optional
    },
    -- It searches with fd, and shows an error when it isn't installed. Debian and Ubuntu
    -- call it fdfind.
    cond = function()
        return vim.fn.executable("fd") == 1 or vim.fn.executable("fdfind") == 1
    end,
    ft = "python", -- Load when opening Python files
    keys = {
        { ",v", "<cmd>VenvSelect<cr>" }, -- Open picker on keymap
    },
    opts = { -- this can be an empty lua table - just showing below for clarity.
        search = {}, -- if you add your own searches, they go here.
        options = {
            -- debug = true,
            -- notify_user_on_venv_activation = true,
        }, -- if you add plugin options, they go here.
    },
}
