-- EJS baked in support
vim.filetype.add({ extension = { ejs = "ejs" } })
vim.treesitter.language.register("embedded_template", "ejs")

vim.o.foldlevelstart = 99

-- Languages where treesitter indent is worse than the builtin indent
local indent_disabled = { python = true }

---@type table<string, boolean>?
local available

--- Whether nvim-treesitter can install a parser for `lang`
---@param lang string
---@return boolean
local function is_available(lang)
    if not available then
        available = {}
        for _, name in ipairs(require("nvim-treesitter").get_available()) do
            available[name] = true
        end
    end
    return available[lang] == true
end

--- Enable treesitter highlighting and indent for a buffer
---@param buf integer
---@param lang string
local function attach(buf, lang)
    if
        not vim.api.nvim_buf_is_valid(buf)
        or not pcall(vim.treesitter.start, buf)
    then
        return
    end

    if not indent_disabled[lang] then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
    callback = function(args)
        vim.wo.foldcolumn = "1"
        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo.foldlevel = 99

        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
            return
        end

        if vim.treesitter.language.add(lang) then
            attach(args.buf, lang)
        elseif is_available(lang) then
            require("nvim-treesitter").install(lang):await(function(err)
                if not err then
                    vim.schedule(function()
                        attach(args.buf, lang)
                    end)
                end
            end)
        end
    end,
})
