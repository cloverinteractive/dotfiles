--- Detect OpenAPI specs by their version field, they can have any file name
---@param filetype string
---@param version_fields string[] Lua patterns
---@return fun(path: string, bufnr: integer?): string?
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

-- The vacuum language server only starts for these filetypes, and nvim doesn't detect them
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
