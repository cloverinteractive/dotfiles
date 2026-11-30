local ok, helpers = pcall(require, "core.helpers")

if not ok then
    return
end

local utils = require("plugins.nightfox.utils")

utils.setup(utils, {
    dark_theme = "nightfox",
    default_theme = "nightfox",
    light_theme = "dayfox",
    themes = {
        "nightfox",
        "dawnfox",
        "dayfox",
        "duskfox",
        "nordfox",
        "terafox",
        "carbonfox",
    },
})

helpers.nmap("<leader>tl", function()
    utils.toggle_lightning(utils)
end, "[T]oggle [L]ightning")

helpers.nmap("<leader>tt", function()
    utils.toggle_themes(utils)
end, "[T]oggle [T]hemes")
