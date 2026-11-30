-- Follows the system appearance. Theme names come from plugins/nightfox/mappings.lua,
-- so <leader>tl / <leader>tt keep working until the system appearance changes again.
return {
    "f-person/auto-dark-mode.nvim",
    dependencies = {
        "EdenEast/nightfox.nvim",
    },
    opts = {
        fallback = "dark", -- used if detection isn't available
        set_dark_mode = function()
            local utils = require("plugins.nightfox.utils")
            utils.set_theme(utils.dark_theme, true)
        end,
        set_light_mode = function()
            local utils = require("plugins.nightfox.utils")
            utils.set_theme(utils.light_theme, true)
        end,
    },
}
