-- Only provides :Copilot, to sign in and out. Suggestions come from lsp/copilot-lsp.lua,
-- attaching here too would run a second copilot server.
return {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    opts = {
        filetypes = { ["*"] = false },
        panel = { enabled = false },
        suggestion = { enabled = false },
    },
}
