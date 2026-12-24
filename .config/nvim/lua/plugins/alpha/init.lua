return {
    "goolord/alpha-nvim",
    cmd = "Alpha",
    -- The dashboard only shows when nvim opens without a file
    event = function()
        return vim.fn.argc() == 0 and { "VimEnter" } or {}
    end,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
        local art = require("plugins.alpha.art")
        local dashboard = require("alpha.themes.dashboard")

        dashboard.section.buttons.val = {
            dashboard.button(
                "n",
                " " .. " New file",
                ":ene <BAR> startinsert <CR>"
            ),
            dashboard.button(
                "f",
                "󰈞 " .. " Find file",
                ":Telescope find_files <CR>"
            ),
            dashboard.button(
                "r",
                "󰊄 " .. " Recent files",
                ":Telescope oldfiles <CR>"
            ),
            dashboard.button(
                "g",
                "󰈬 " .. " Find text",
                ":Telescope live_grep <CR>"
            ),
            dashboard.button("c", " " .. " Config", ":e $MYVIMRC <CR>"),
            dashboard.button(
                "s",
                " " .. " Open last session",
                [[:lua require("persistence").load() <cr>]]
            ),
            dashboard.button("l", "󰒲 " .. " Lazy", ":Lazy<CR>"),
            dashboard.button("q", " " .. " Quit", ":qa<CR>"),
        }

        for _, button in ipairs(dashboard.section.buttons.val) do
            button.opts.hl = "AlphaButtons"
            button.opts.hl_shortcut = "AlphaShortcut"
        end

        local lines, highlights = art.load(
            (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config"))
                .. "/art/thisisfine.sh"
        )
        local picture = {
            type = "text",
            val = lines or {},
            opts = { position = "center", hl = highlights },
        }

        vim.api.nvim_create_autocmd("ColorScheme", {
            group = vim.api.nvim_create_augroup("AlphaArt", { clear = true }),
            callback = art.restore_highlights,
        })

        dashboard.section.header.val = "  𝕟 𝕖 𝕠 𝕧 𝕚 𝕞  "

        dashboard.config.layout = {
            { type = "padding", val = 1 },
            picture,
            { type = "padding", val = 5 },
            dashboard.section.header,
            { type = "padding", val = 2 },
            dashboard.section.buttons,
            { type = "padding", val = 1 },
            dashboard.section.footer,
        }

        return dashboard.config
    end,
}
