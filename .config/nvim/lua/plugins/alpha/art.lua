-- Turns the 24-bit color escapes of an art script like .config/art/thisisfine.sh
-- into lines and highlights alpha draws as text, in the same frame as the rest of
-- the dashboard instead of waiting for a terminal job to render it.
local M = {}

---@type table<string, vim.api.keyset.highlight>
local groups = {}

---@param fg string|nil rrggbb
---@param bg string|nil rrggbb
---@return string|nil
local function group_for(fg, bg)
    if not fg and not bg then
        return nil
    end

    local name = "AlphaArt" .. (fg or "none") .. (bg or "none")
    if not groups[name] then
        groups[name] = { fg = fg and "#" .. fg, bg = bg and "#" .. bg }
        vim.api.nvim_set_hl(0, name, groups[name])
    end

    return name
end

---@param params string the numbers between "\e[" and "m"
---@param state { fg: string|nil, bg: string|nil }
local function apply_sgr(params, state)
    local codes = {}
    for n in params:gmatch("%d+") do
        codes[#codes + 1] = tonumber(n)
    end

    if #codes == 0 then
        state.fg, state.bg = nil, nil
        return
    end

    local i = 1
    while i <= #codes do
        local code = codes[i]
        if code == 0 then
            state.fg, state.bg = nil, nil
        elseif code == 39 then
            state.fg = nil
        elseif code == 49 then
            state.bg = nil
        elseif (code == 38 or code == 48) and codes[i + 1] == 2 then
            local color = string.format(
                "%02x%02x%02x",
                codes[i + 2],
                codes[i + 3],
                codes[i + 4]
            )
            if code == 38 then
                state.fg = color
            else
                state.bg = color
            end
            i = i + 4
        end
        i = i + 1
    end
end

--- Reads the string the script prints and splits it into lines and highlights
---@param path string
---@return string[]|nil lines
---@return table[]|nil highlights per line, as { group, start_col, end_col }
function M.load(path)
    local file = io.open(path)
    if not file then
        return nil
    end

    local content = file:read("*a")
    file:close()

    local body = content:match('printf "(.*)"')
    if not body then
        return nil
    end

    local lines, highlights = {}, {}
    local state = {}

    for raw in body:gmatch("[^\n]+") do
        local text, line_hl = {}, {}
        local col, pos = 0, 1

        while pos <= #raw do
            local _, stop, params = raw:find("^\\e%[([%d;]*)m", pos)
            if stop then
                apply_sgr(params, state)
                pos = stop + 1
            else
                local next_escape = raw:find("\\e%[", pos) or (#raw + 1)
                local chunk = raw:sub(pos, next_escape - 1)
                local group = group_for(state.fg, state.bg)
                if group then
                    line_hl[#line_hl + 1] = { group, col, col + #chunk }
                end
                text[#text + 1] = chunk
                col = col + #chunk
                pos = next_escape
            end
        end

        lines[#lines + 1] = table.concat(text)
        highlights[#highlights + 1] = line_hl
    end

    return lines, highlights
end

--- :colorscheme clears every highlight group, this defines the art's again
function M.restore_highlights()
    for name, hl in pairs(groups) do
        vim.api.nvim_set_hl(0, name, hl)
    end
end

return M
