return {
    "chipsenkbeil/org-roam.nvim",
    tag = "0.2.0",
    -- Load after startup, or right away when opening an org file so its
    -- FileType autocmd still creates the buffer keymaps
    event = "VeryLazy",
    ft = { "org" },
    dependencies = {
        {
            "nvim-treesitter/nvim-treesitter",
        },
        {
            "nvim-orgmode/orgmode",
            tag = "0.7.0",
        },
    },
    config = function()
        require("org-roam").setup({
            directory = "~/orgfiles/org_roam_files",
        })
    end,
}
