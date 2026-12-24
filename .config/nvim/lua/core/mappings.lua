local has_helpers, helpers = pcall(require, "core.helpers")

if not has_helpers then
    return
end

--- Whether the program in the terminal reads single keys, like claude, fzf and editors do.
--- They turn off the terminal's canonical mode, which sends input a line at a time.
---@return boolean
local function reads_keys()
    local tty = vim.api.nvim_get_chan_info(vim.bo.channel).pty
    if not tty then
        return false
    end

    -- stty takes the terminal from stdin, its option for it differs between Linux and macOS
    local stty = vim.system({ "sh", "-c", 'stty -a <"$1"', "sh", tty }):wait()
    if not (stty.stdout or ""):find("-icanon", 1, true) then
        return false
    end

    -- Shells read single keys too. At the prompt the shell's process group is the
    -- terminal's foreground one. comm can be a path, and starts with - in login shells.
    local ps = vim.system({
        "ps",
        "-o",
        "pgid=,tpgid=,comm=",
        "-p",
        tostring(vim.b.terminal_job_pid),
    }):wait()
    local group, foreground, command = (ps.stdout or ""):match(
        "(%d+)%s+(%d+)%s+(.-)%s*$"
    )
    local is_shell = command
        and vim.fs.basename(command):gsub("^%-", "")
            == vim.fs.basename(vim.o.shell)
    return not (is_shell and group == foreground)
end

-- Terminal, a second <Esc> goes to the program if it reads single keys
helpers.tmap("<Esc>", "<C-\\><C-n>", "Exit terminal mode")

vim.api.nvim_create_autocmd("TermOpen", {
    group = vim.api.nvim_create_augroup("UserTerminalEsc", { clear = true }),
    callback = function(ev)
        -- The mapping isn't recursive, so this <Esc> reaches the program
        helpers.nmap("<Esc>", function()
            return reads_keys() and "i<Esc>" or "<Esc>"
        end, {
            buffer = ev.buf,
            expr = true,
            desc = "Send Esc to the program in the terminal",
        })
    end,
})
