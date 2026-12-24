return {
    "nvim-orgmode/orgmode",
    -- Maps everything under <leader>o when it loads
    keys = { { "<leader>o", desc = "Org" } },
    cmd = "Org",
    ft = { "org" },
    config = function()
        require("orgmode").setup({
            org_agenda_files = "~/orgfiles/**/*",
            org_default_notes_file = "~/orgfiles/refile.org",
            mappings = {
                org_return_uses_meta_return = true,
            },
        })
    end,
}
