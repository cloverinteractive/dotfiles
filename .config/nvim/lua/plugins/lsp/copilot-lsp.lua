--- Turn copilot_ls off for the session when it reports there's no GitHub login.
--- Replaces the plugin's handler, which opens a sign-in popup instead.
---@param err lsp.ResponseError?
---@param result { kind: string, message?: string }
local function on_status(err, result)
    if
        err
        or result.kind ~= "Error"
        or not (result.message or ""):find("not signed into", 1, true)
        or not vim.lsp.is_enabled("copilot_ls")
    then
        return
    end

    vim.lsp.enable("copilot_ls", false)
    -- The plugin's autocmds keep using the stopped client
    vim.api.nvim_create_augroup("copilotlsp.init", { clear = true })
    vim.notify(
        "Copilot suggestions are off, run :Copilot auth signin and restart nvim to use them"
    )
end

return {
    "copilotlsp-nvim/copilot-lsp",
    init = function()
        vim.g.copilot_nes_debounce = 500
        vim.lsp.config("copilot_ls", {
            handlers = { didChangeStatus = on_status },
        })
        -- copilot_ls is enabled in nvim-lspconfig.lua, after the blink.cmp loader
        vim.keymap.set("n", "<tab>", function()
            local bufnr = vim.api.nvim_get_current_buf()
            local state = vim.b[bufnr].nes_state
            if state then
                -- Try to jump to the start of the suggestion edit.
                -- If already at the start, then apply the pending suggestion and jump to the end of the edit.
                local _ = require("copilot-lsp.nes").walk_cursor_start_edit()
                    or (
                        require("copilot-lsp.nes").apply_pending_nes()
                        and require("copilot-lsp.nes").walk_cursor_end_edit()
                    )
                return nil
            else
                -- Resolving the terminal's inability to distinguish between `TAB` and `<C-i>` in normal mode
                return "<C-i>"
            end
        end, { desc = "Accept Copilot NES suggestion", expr = true })
    end,
}
