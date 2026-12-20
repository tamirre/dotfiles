-- Jump to the next/previous error in the project, wrapping around at the ends.
-- clangd only reports on open files, so the repo's C/C++ sources are loaded as
-- hidden buffers first. Saved header changes are picked up, unsaved ones are not.
local MAX_FILES = 50

local function less(a, b)
    if a.name ~= b.name then return a.name < b.name end
    return a.lnum < b.lnum
end

local function load_sources()
    local root = vim.fs.root(0, ".git") or vim.fs.root(vim.fn.getcwd(), ".git")
    if not root then return end
    local files = vim.fn.systemlist({ "git", "-C", root, "ls-files", "-co", "--exclude-standard",
        "--", "*.c", "*.cpp", "*.cc", ":!:*third_party/*" })
    if vim.v.shell_error ~= 0 then return end
    if #files > MAX_FILES then
        vim.notify("Too many sources, only checking open files", vim.log.levels.WARN)
        return
    end

    local pending = {}
    local au = vim.api.nvim_create_autocmd("DiagnosticChanged", {
        callback = function(ev) pending[ev.buf] = nil end,
    })
    for _, f in ipairs(files) do
        local path = root .. "/" .. f
        if vim.uv.fs_stat(path) then
            local buf = vim.fn.bufadd(path)
            if not vim.api.nvim_buf_is_loaded(buf) then
                pending[buf] = true
                if not pcall(vim.fn.bufload, buf) then pending[buf] = nil end
            end
        end
    end
    -- Only waits when something was newly loaded
    if next(pending) and not vim.wait(5000, function() return next(pending) == nil end, 20) then
        vim.notify("clangd is still checking some files, try again in a moment", vim.log.levels.WARN)
    end
    vim.api.nvim_del_autocmd(au)
end

return function(dir)
    load_sources()
    local errs = vim.diagnostic.get(nil, { severity = vim.diagnostic.severity.ERROR })
    if #errs == 0 then
        vim.notify("No errors")
        return
    end
    for _, e in ipairs(errs) do
        e.name = vim.api.nvim_buf_get_name(e.bufnr)
    end
    table.sort(errs, less)

    local cur = {
        name = vim.api.nvim_buf_get_name(0),
        lnum = vim.api.nvim_win_get_cursor(0)[1] - 1,
    }
    local target
    if dir > 0 then
        target = errs[1]
        for _, e in ipairs(errs) do
            if less(cur, e) then target = e break end
        end
    else
        target = errs[#errs]
        for i = #errs, 1, -1 do
            if less(errs[i], cur) then target = errs[i] break end
        end
    end

    vim.cmd("normal! m'") -- so <C-o> jumps back
    vim.bo[target.bufnr].buflisted = true
    vim.api.nvim_win_set_buf(0, target.bufnr)
    pcall(vim.api.nvim_win_set_cursor, 0, { target.lnum + 1, target.col })
    vim.schedule(function() vim.diagnostic.open_float({ scope = "line", focus = false }) end)
end
