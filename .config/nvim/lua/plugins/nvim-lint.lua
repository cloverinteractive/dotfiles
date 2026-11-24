return {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
        local lint = require("lint")

        lint.linters_by_ft = {
            javascript = { "eslint_d" },
            typescript = { "eslint_d" },
            javascriptreact = { "eslint_d" },
            typescriptreact = { "eslint_d" },
            python = { "flake8" },
        }

        -- linters_by_ft has no wildcard key, these run for every filetype
        local all_filetypes = { "typos" }

        --- Skip linters whose executable is missing (e.g. flake8 before
        --- venv-selector activates the project venv) instead of erroring
        ---@param linter lint.Linter
        local function is_installed(linter)
            local cmd = type(linter.cmd) == "function" and linter.cmd()
                or linter.cmd
            return vim.fn.executable(cmd) == 1
        end

        local lint_augroup =
            vim.api.nvim_create_augroup("lint", { clear = true })

        vim.api.nvim_create_autocmd(
            { "BufEnter", "BufWritePost", "InsertLeave" },
            {
                group = lint_augroup,
                callback = function()
                    lint.try_lint(nil, { filter = is_installed })
                    lint.try_lint(all_filetypes, { filter = is_installed })
                end,
            }
        )
    end,
}
