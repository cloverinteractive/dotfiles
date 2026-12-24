local servers = {
    "bashls",
    "dockerls",
    "hls",
    "lua_ls",
    "nil_ls",
    "prismals",
    "purescriptls",
    "pyright",
    "tailwindcss",
    "ts_ls",
    "vacuum",
}

-- Servers whose cmd is a function, which prefers the copy in the project's node_modules
local node_servers = {
    tailwindcss = "tailwindcss-language-server",
    ts_ls = "typescript-language-server",
}

-- Filetypes with an LSP client that is not started through vim.lsp.enable()
local extra_filetypes = { "rust" } -- rustaceanvim

-- Prose that tailwindcss lists as its filetypes, copilot_ls stays out of it
local prose_filetypes = { "markdown" }

--- Detect OpenAPI specs by their version field, they can have any file name
---@param filetype string
---@param version_fields string[] Lua patterns
local function detect_openapi(filetype, version_fields)
    return function(_, bufnr)
        if not bufnr then
            return
        end
        for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
            for _, field in ipairs(version_fields) do
                if line:find(field) then
                    return filetype
                end
            end
        end
    end
end

-- vacuum only starts for these filetypes, and nvim doesn't detect them
vim.filetype.add({
    -- The names the OpenAPI spec recommends, also for files that are still empty
    filename = {
        ["openapi.json"] = "json.openapi",
        ["openapi.yaml"] = "yaml.openapi",
    },
    pattern = {
        [".*%.json"] = detect_openapi("json.openapi", {
            '"openapi"%s*:%s*"3%.',
            '"swagger"%s*:%s*"2%.0"',
        }),
        [".*%.ya?ml"] = detect_openapi("yaml.openapi", {
            "^openapi:%s*[\"']?3%.",
            "^swagger:%s*[\"']?2%.0",
        }),
    },
})

--- Filetypes that have a language server
---@return string[]
local function lsp_filetypes()
    local filetypes = vim.list_extend({}, extra_filetypes)
    for _, name in ipairs(servers) do
        vim.list_extend(filetypes, vim.lsp.config[name].filetypes or {})
    end
    return filetypes
end

--- Limit copilot_ls (from copilot-lsp) to code. On its own it attaches to every buffer,
--- and sends notes, commit messages and secrets to copilot.
---@param filetypes string[]
local function limit_copilot(filetypes)
    vim.lsp.config("copilot_ls", {
        filetypes = vim.tbl_filter(function(filetype)
            return not vim.tbl_contains(prose_filetypes, filetype)
        end, filetypes),
    })
end

--- Whether a node server is in a node_modules of the working directory or its parents
---@param executable string
---@return boolean
local function in_node_modules(executable)
    local dirs =
        vim.fs.find("node_modules", { upward = true, limit = math.huge })
    return vim.iter(dirs):any(function(dir)
        return vim.fn.executable(dir .. "/.bin/" .. executable) == 1
    end)
end

---@param name string
---@return boolean
local function is_installed(name)
    local node_executable = node_servers[name]
    if node_executable then
        return vim.fn.executable(node_executable) == 1
            or in_node_modules(node_executable)
    end
    return vim.fn.executable(vim.lsp.config[name].cmd[1]) == 1
end

--- Enable the servers that are installed. Enabling a missing one makes :checkhealth warn,
--- and the node ones show an error when a file opens. Each is enabled once, so copilot_ls
--- stays off after it turns itself off.
---@param names string[]
local function enable_installed(names)
    local missing = names

    local function enable()
        local installed = vim.tbl_filter(is_installed, missing)
        missing = vim.tbl_filter(function(name)
            return not vim.tbl_contains(installed, name)
        end, missing)
        vim.lsp.enable(installed)
    end

    enable()

    -- Pick up servers installed from :Mason without a restart
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup(
            "UserEnableInstalled",
            { clear = true }
        ),
        pattern = "mason",
        once = true,
        callback = function()
            require("mason-registry"):on(
                "package:install:success",
                vim.schedule_wrap(enable)
            )
        end,
    })
end

--- Load blink.cmp right before a server starts, only for filetypes that have one.
--- blink's plugin/blink-cmp.lua sets the completion capabilities on vim.lsp.config("*")
--- when it loads. This autocmd must be created before the first vim.lsp.enable() call
--- anywhere in the config, so it runs before the LSP start autocmd.
---@param filetypes string[]
local function load_blink_for(filetypes)
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserLoadBlink", { clear = true }),
        pattern = filetypes,
        once = true,
        callback = function()
            require("lazy").load({ plugins = { "blink.cmp" } })
        end,
    })
end

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "mason-org/mason.nvim",
        "copilotlsp-nvim/copilot-lsp", -- has the copilot_ls config
    },
    config = function()
        local filetypes = lsp_filetypes()

        load_blink_for(filetypes)
        limit_copilot(filetypes)
        enable_installed(vim.list_extend({ "copilot_ls" }, servers))
    end,
}
