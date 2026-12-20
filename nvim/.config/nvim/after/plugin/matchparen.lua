-- The built-in matchparen plugin also highlights a pair when the cursor is
-- just *after* a bracket in insert mode. Only keep the highlight while the
-- cursor is directly on a bracket.
-- This runs after matchparen's own autocommands, since after/ is loaded later.
vim.api.nvim_create_autocmd({
    'CursorMoved', 'CursorMovedI', 'TextChanged', 'TextChangedI', 'InsertEnter', 'InsertLeave',
}, {
    group = vim.api.nvim_create_augroup('MatchParenOnlyUnderCursor', { clear = true }),
    callback = function()
        local ids = vim.w.matchparen_ids
        if not ids or #ids == 0 then return end

        local char = vim.fn.matchstr(vim.fn.getline('.'), '\\%' .. vim.fn.col('.') .. 'c.')
        for _, pair in ipairs(vim.split(vim.bo.matchpairs, ',')) do
            if char ~= '' and vim.tbl_contains(vim.split(pair, ':'), char) then return end
        end

        for _, id in ipairs(ids) do
            pcall(vim.fn.matchdelete, id)
        end
        vim.w.matchparen_ids = {}
        vim.w.paren_hl_on = 0
    end,
})
