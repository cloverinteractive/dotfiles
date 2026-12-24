-- Loads every plugin after the normal startup and exits with 1 if anything reported an
-- error, or if a check below fails. `nvim -l` would skip the user config, so run it with -c:
--   nvim --headless init.lua -c "luafile ../../.github/scripts/nvim-check.lua"
local config_dir = vim.fn.getcwd()
local errors = {}

---@param message string
local function fail(message)
    table.insert(errors, message)
end

--- Let scheduled callbacks, plugins and language servers run
---@param ms integer
local function wait(ms)
    vim.wait(ms, function()
        return false
    end)
end

--- Lines of a :checkhealth report
---@param name string
---@return string[]
local function health(name)
    vim.cmd("checkhealth " .. name)
    return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end

--- Plugins that load on a key, command or event don't run on a normal startup
local function check_plugins_load()
    local names = vim.tbl_map(function(plugin)
        return plugin.name
    end, require("lazy").plugins())

    vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
    require("lazy").load({ plugins = names })
    wait(5000)
end

local function check_plugins_documented()
    local readme =
        table.concat(vim.fn.readfile(config_dir .. "/README.md"), "\n")
    for _, plugin in ipairs(require("lazy").plugins()) do
        local url = plugin.url:gsub("%.git$", "")
        if not readme:find("(" .. url .. ")", 1, true) then
            fail(plugin.name .. " isn't in .config/nvim/README.md")
        end
    end
end

--- The runner has no language servers, so this also checks that missing ones are skipped
local function check_lsp_health()
    for _, line in ipairs(health("vim.lsp")) do
        if line:find("WARNING") or line:find("ERROR") then
            fail("checkhealth vim.lsp: " .. line)
        end
    end
end

--- Only deprecated calls made by this config, plugins have their own
local function check_deprecated()
    local warning
    for _, line in ipairs(health("vim.deprecated")) do
        if line:find("WARNING") then
            warning = line
        elseif warning and line:find(config_dir, 1, true) then
            fail(warning .. "\n" .. line)
        end
    end
end

local function check_openapi_filetypes()
    local cases = {
        { "api.yaml", "openapi: 3.1.0", "yaml.openapi" },
        { "api.yml", 'swagger: "2.0"', "yaml.openapi" },
        { "api.json", '{"openapi": "3.0.1"}', "json.openapi" },
        { "other.yaml", "name: test", "yaml" },
        { "other.json", '{"name": "test"}', "json" },
    }
    for _, case in ipairs(cases) do
        local name, content, expected = unpack(case)
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { content })
        local filetype = vim.filetype.match({ filename = name, buf = buf })
        if filetype ~= expected then
            fail(
                ("%s is %s instead of %s"):format(
                    name,
                    tostring(filetype),
                    expected
                )
            )
        end
    end
end

local function check_messages()
    local messages = vim.api.nvim_exec2("messages", { output = true }).output
    for line in messages:gmatch("[^\n]+") do
        if line:match("^E%d+:") or line:match("[Ee]rror") then
            fail(line)
        end
    end

    if vim.v.errmsg ~= "" then
        fail(vim.v.errmsg)
    end
end

local function run()
    -- Time for what starts with nvim
    wait(5000)

    if package.loaded["lazy"] then
        check_plugins_load()
        check_plugins_documented()
        check_lsp_health()
        check_deprecated()
        check_openapi_filetypes()
    else
        fail("lazy.nvim was not loaded, the config didn't run")
    end
    check_messages()
end

local notify = vim.notify
vim.notify = function(msg, level, opts)
    if level and level >= vim.log.levels.ERROR then
        fail(msg)
    end
    return notify(msg, level, opts)
end

-- -c runs before VimEnter, which some plugins wait for
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = vim.schedule_wrap(function()
        local ok, err = xpcall(run, debug.traceback)
        if not ok then
            fail(err)
        end

        if #errors > 0 then
            io.stderr:write("\n" .. table.concat(errors, "\n") .. "\n")
            vim.cmd("cquit 1")
        end

        io.stdout:write("\nnvim started without errors\n")
        vim.cmd("qall!")
    end),
})
