local ollama_endpoint = "http://127.0.0.1:11434"
local ollama_model = "qwen2.5-coder:3b"

--- Whether ollama is running and has the model pulled
local function ollama_ready()
    if vim.fn.executable("curl") == 0 then
        return false
    end

    local result = vim.system({
        "curl",
        "--silent",
        "--fail",
        "--max-time",
        "1",
        ollama_endpoint .. "/api/tags",
    }, { text = true }):wait()
    if result.code ~= 0 then
        return false
    end

    local ok, body = pcall(vim.json.decode, result.stdout)
    if not ok or type(body) ~= "table" then
        return false
    end

    return vim.iter(body.models or {}):any(function(model)
        return model.name == ollama_model
    end)
end

return {
    "yetone/avante.nvim",
    -- Loads on first use, it's slow and ollama_ready() waits for a request. Avante maps
    -- everything under <leader>a when it loads.
    keys = { { "<leader>a", mode = { "n", "v" }, desc = "Avante" } },
    cmd = {
        "Avante",
        "AvanteACPModels",
        "AvanteACPModes",
        "AvanteAsk",
        "AvanteBuild",
        "AvanteChat",
        "AvanteChatNew",
        "AvanteClear",
        "AvanteEdit",
        "AvanteFocus",
        "AvanteHistory",
        "AvanteModels",
        "AvanteRefresh",
        "AvanteShowRepoMap",
        "AvanteStop",
        "AvanteSwitchProvider",
        "AvanteToggle",
    },
    version = false, -- set this if you want to always pull the latest change
    opts = function()
        local use_ollama = ollama_ready()

        return {
            -- Local model first, it needs no account or API key
            provider = use_ollama and "ollama" or "copilot",
            -- Agentic mode depends on tools, which are disabled for ollama below
            mode = use_ollama and "legacy" or "agentic",
            providers = {
                copilot = {
                    model = "gpt-4o-2024-11-20",
                },
                ollama = {
                    endpoint = ollama_endpoint,
                    model = ollama_model,
                    -- avante hides ollama from its model selector without this
                    is_env_set = function()
                        return require("avante.providers.ollama").check_endpoint_alive()
                    end,
                    -- The model writes tool calls as plain text, avante can't run those
                    disable_tools = true,
                    context_window = 8192,
                    extra_request_body = {
                        -- ollama's default of 4096 tokens cuts off longer files
                        options = { num_ctx = 8192 },
                    },
                },
            },
        }
    end,
    -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
    build = "make",
    -- build = "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false" -- for windows
    dependencies = {
        "nvim-lua/plenary.nvim",
        "MunifTanjim/nui.nvim",
        {
            "ColinKennedy/mega.cmdparse",
            dependencies = { "ColinKennedy/mega.logging" },
        },
        -- Optional deps below
        "nvim-treesitter/nvim-treesitter",
        -- Also draws the prompts for LSP rename and code actions, so it can't wait for avante
        { "stevearc/dressing.nvim", event = "VeryLazy" },
        "nvim-telescope/telescope.nvim",
        "ibhagwan/fzf-lua",
        "nvim-tree/nvim-web-devicons",
        {
            -- support for image pasting
            "HakonHarnes/img-clip.nvim",
            event = "VeryLazy",
            opts = {
                -- recommended settings
                default = {
                    embed_image_as_base64 = false,
                    prompt_for_file_name = false,
                    drag_and_drop = {
                        insert_mode = true,
                    },
                    -- required for Windows users
                    use_absolute_path = true,
                },
            },
        },
        {
            -- Make sure to set this up properly if you have lazy=true
            "MeanderingProgrammer/render-markdown.nvim",
            opts = {
                file_types = { "markdown", "Avante" },
            },
            ft = { "markdown", "Avante" },
        },
    },
}
