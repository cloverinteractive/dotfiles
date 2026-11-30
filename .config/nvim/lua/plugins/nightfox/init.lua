return {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 1000, -- load before other plugins so their highlights see the theme
    config = function()
        require("nightfox").setup({
            options = {
                styles = {
                    comments = "italic",
                    keywords = "bold",
                    types = "italic,bold",
                },
            },
        })

        require("plugins.nightfox.mappings")
    end,
}
