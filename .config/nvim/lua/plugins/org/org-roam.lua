return {
    "chipsenkbeil/org-roam.nvim",
    tag = "0.2.0",
    -- Loads on first use, it's the slowest plugin here. It maps everything under
    -- <leader>n when it loads.
    keys = { { "<leader>n", mode = { "n", "v" }, desc = "Org roam" } },
    cmd = { "RoamReset", "RoamSave", "RoamUpdate" },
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
