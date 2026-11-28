-- Runs after the normal startup, waits for lazy-loaded plugins, then exits with 1 if
-- anything reported an error. `nvim -l` would skip the user config, so run it with -c:
--   nvim --headless init.lua -c "luafile ../../.github/scripts/nvim-check.lua"
local errors = {}

if not package.loaded["lazy"] then
    table.insert(errors, "lazy.nvim was not loaded, the config didn't run")
end

local notify = vim.notify
vim.notify = function(msg, level, opts)
    if level and level >= vim.log.levels.ERROR then
        table.insert(errors, msg)
    end
    return notify(msg, level, opts)
end

-- Give lazy-loaded plugins and the LSP time to start
vim.wait(5000, function()
    return false
end)

local messages = vim.api.nvim_exec2("messages", { output = true }).output
for line in messages:gmatch("[^\n]+") do
    if line:match("^E%d+:") or line:match("[Ee]rror") then
        table.insert(errors, line)
    end
end

if vim.v.errmsg ~= "" then
    table.insert(errors, vim.v.errmsg)
end

if #errors > 0 then
    io.stderr:write(table.concat(errors, "\n") .. "\n")
    vim.cmd("cquit 1")
end

io.stdout:write("nvim started without errors\n")
vim.cmd("qall!")
