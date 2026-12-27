-- NOTE: to make any of this work you need a language server.
-- If you don't know what that is, watch this 5 min video:
-- https://www.youtube.com/watch?v=LaS32vctfOY

-- Reserve a space in the gutter
-- vim.opt.signcolumn = 'yes'

-- Add cmp_nvim_lsp capabilities settings to lspconfig
-- This should be executed before you configure any language server
local lspconfig_defaults = require('lspconfig').util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
    'force',
    lspconfig_defaults.capabilities,
    require('cmp_nvim_lsp').default_capabilities()
)

-- Show the function signature while typing its arguments
require('lsp_signature').setup({
    hint_enable = false,                   -- no inline virtual text, just the popup
    floating_window_above_cur_line = true, -- stay clear of the cmp menu
    handler_opts = { border = 'rounded' },
})

-- Peek the definition under the cursor in a floating window without jumping.
-- The float shows the real buffer, so LSP mappings work in it (and edits are
-- edits to the real file). Peeking again from inside reuses the same frame, with
-- <C-o>/<C-i> to go back and forth. q, <Esc> or <C-c> closes it, Enter opens the
-- file in the original window, and moving to a normal window closes it too.
local function is_peek(win)
    return vim.api.nvim_win_is_valid(win) and vim.w[win].peek_parent ~= nil
end

local function close_peek()
    local win = vim.api.nvim_get_current_win()
    if not is_peek(win) then return end
    local parent = vim.w[win].peek_parent
    if vim.api.nvim_win_is_valid(parent) then
        vim.api.nvim_set_current_win(parent)
    end
    vim.api.nvim_win_close(win, false)
end

-- Open the peeked file at the cursor in the window the peek came from
local function jump_to_peek()
    local win = vim.api.nvim_get_current_win()
    if not is_peek(win) then return end
    local buf = vim.api.nvim_get_current_buf()
    local pos = vim.api.nvim_win_get_cursor(win)
    local parent = vim.w[win].peek_parent
    if not vim.api.nvim_win_is_valid(parent) then return end
    close_peek()
    vim.cmd("normal! m'") -- so <C-o> returns here
    vim.bo[buf].buflisted = true
    vim.api.nvim_win_set_buf(parent, buf)
    vim.api.nvim_win_set_cursor(parent, pos)
    vim.cmd('normal! zz')
end

local function update_peek_title()
    local win = vim.api.nvim_get_current_win()
    if not is_peek(win) then return end
    vim.api.nvim_win_set_config(win, {
        title = string.format(' %s:%d ', vim.fn.expand('%:~:.'), vim.fn.line('.')),
    })
end

local peek_group = vim.api.nvim_create_augroup('peek_definition', { clear = true })

vim.api.nvim_create_autocmd('WinEnter', {
    group = peek_group,
    desc = 'Close the peek window when moving to a normal window',
    callback = vim.schedule_wrap(function()
        if vim.api.nvim_win_get_config(0).relative ~= '' then return end
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if is_peek(win) then vim.api.nvim_win_close(win, false) end
        end
    end),
})

vim.api.nvim_create_autocmd({ 'BufEnter', 'CursorMoved' }, {
    group = peek_group,
    desc = 'Keep the peek window title in sync while navigating',
    callback = update_peek_title,
})

-- Only act inside a peek window; elsewhere the keys keep their normal meaning
local function peek_map(key, action, desc, fallback)
    vim.keymap.set('n', key, function()
        if is_peek(vim.api.nvim_get_current_win()) then
            vim.schedule(action)
            return ''
        end
        return fallback or key
    end, { expr = true, desc = desc })
end
peek_map('q', close_peek, 'Close peek window / record macro')
-- fallback keeps the <Esc> mapping from set.lua
peek_map('<Esc>', close_peek, 'Close peek window / clear search highlight', '<cmd>noh<CR><Esc>')
peek_map('<C-c>', close_peek, 'Close peek window')
peek_map('<CR>', jump_to_peek, 'Open peeked file / next line')

-- Open the frame on whichever side of the cursor has more room
local function open_peek_window(buf)
    local parent = vim.api.nvim_get_current_win()
    local row = vim.fn.screenrow()
    local above, below = row - 1, vim.o.lines - vim.o.cmdheight - row - 1
    local up = above > below
    local win = vim.api.nvim_open_win(buf, true, {
        relative = 'cursor',
        anchor = up and 'SW' or 'NW',
        row = up and 0 or 1,
        col = 0,
        width = math.max(1, math.min(120, vim.o.columns - 4)),
        height = math.max(1, math.min(25, math.max(above, below) - 2)),
        border = 'rounded',
    })
    vim.w[win].peek_parent = parent
    vim.cmd('clearjumps') -- don't let <C-o> walk into the parent's history
    return win
end

-- Run on_choice with the only item, or let the user pick from a menu at the
-- cursor that looks like the completion menu. j/k, arrows or <C-n>/<C-p> move,
-- Enter, Tab or <C-y> accept, and q, <Esc> or <C-c> cancel.
local function pick_location(items, title, on_choice)
    if #items == 0 then return end
    if #items == 1 then return on_choice(items[1]) end

    local lines, width = {}, vim.fn.strdisplaywidth(title) + 2
    for i, item in ipairs(items) do
        lines[i] = string.format(' %s:%d  %s ',
            vim.fn.fnamemodify(item.filename, ':t'), item.lnum, vim.trim(item.text):gsub('%s+', ' '))
        width = math.max(width, vim.fn.strdisplaywidth(lines[i]))
    end

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = 'wipe'

    local parent = vim.api.nvim_get_current_win()
    local row = vim.fn.screenrow()
    local above, below = row - 1, vim.o.lines - vim.o.cmdheight - row - 1
    local up = below < #items + 2 and above > below
    local win = vim.api.nvim_open_win(buf, true, {
        relative = 'cursor',
        anchor = up and 'SW' or 'NW',
        row = up and 0 or 1,
        col = 0,
        width = math.max(1, math.min(width, vim.o.columns - 4)),
        height = math.max(1, math.min(#items, 10, math.max(above, below) - 2)),
        style = 'minimal',
        border = 'rounded',
        title = ' ' .. title .. ' ',
    })
    vim.wo[win].wrap = false
    vim.wo[win].cursorline = true
    vim.wo[win].winhighlight = 'Normal:Pmenu,NormalFloat:Pmenu,CursorLine:PmenuSel'

    local function close()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    end
    local function accept()
        local item = items[vim.api.nvim_win_get_cursor(win)[1]]
        if vim.api.nvim_win_is_valid(parent) then vim.api.nvim_set_current_win(parent) end
        close()
        on_choice(item)
    end
    local function map(keys, action)
        for _, key in ipairs(keys) do
            vim.keymap.set('n', key, action, { buffer = buf, nowait = true })
        end
    end
    map({ '<CR>', '<Tab>', '<C-y>' }, accept)
    map({ 'q', '<Esc>', '<C-c>' }, function()
        if vim.api.nvim_win_is_valid(parent) then vim.api.nvim_set_current_win(parent) end
        close()
    end)
    map({ '<C-n>' }, 'j')
    map({ '<C-p>' }, 'k')
    vim.api.nvim_create_autocmd('WinLeave', {
        buffer = buf,
        once = true,
        callback = vim.schedule_wrap(close),
    })
end

local function show_peek(item)
    local buf = vim.fn.bufadd(item.filename)
    vim.fn.bufload(buf)

    local win = vim.api.nvim_get_current_win()
    if is_peek(win) then
        vim.cmd("normal! m'")
        vim.api.nvim_win_set_buf(win, buf)
    else
        win = open_peek_window(buf)
    end
    vim.api.nvim_win_set_cursor(win, { item.lnum, item.col - 1 })
    vim.cmd('normal! zt')
    update_peek_title()
end

local function peek_definition()
    vim.lsp.buf.definition({
        on_list = function(list)
            pick_location(list.items, 'Peek definition', show_peek)
        end,
    })
end

-- Find the symbol called `name` in the source file belonging to a header (or the
-- other way round), and call on_done with its locations. Without a
-- compile_commands.json clangd only knows the files that are open, and it parses
-- .h files as C++, so it can't connect them to the definitions in a .c file.
-- The file is loaded as a hidden buffer, which also lets clangd index it.
local function find_in_counterpart(name, on_done)
    local buf = vim.api.nvim_get_current_buf()
    local client = vim.lsp.get_clients({ bufnr = buf, name = 'clangd' })[1]
    if not client then return on_done({}) end

    client:request('textDocument/switchSourceHeader', vim.lsp.util.make_text_document_params(buf),
        function(err, uri)
            if err or not uri or uri == '' then return on_done({}) end
            local other = vim.uri_to_bufnr(uri)
            if not pcall(vim.fn.bufload, other) then return on_done({}) end
            vim.lsp.buf_attach_client(other, client.id)

            -- Answered once clangd has parsed the file
            client:request('textDocument/documentSymbol', { textDocument = { uri = uri } },
                function(_, symbols)
                    local locations = {}
                    local function collect(list)
                        for _, symbol in ipairs(list or {}) do
                            -- Methods are called Class::method in a source file
                            if symbol.name:match('[^:]+$') == name then
                                table.insert(locations, { uri = uri, range = symbol.selectionRange })
                            end
                            collect(symbol.children)
                        end
                    end
                    collect(symbols)
                    on_done(vim.lsp.util.locations_to_items(locations, client.offset_encoding))
                end, other)
        end, buf)
end

-- Go to the definition, or to the declaration when already on the definition.
-- Some servers (clangd) toggle by themselves, others return the same spot again.
local function goto_definition()
    local start_buf = vim.api.nvim_get_current_buf()
    local name = vim.fn.expand('<cword>')
    local file = vim.api.nvim_buf_get_name(0)
    local pos = vim.api.nvim_win_get_cursor(0)
    local lnum, col = pos[1], pos[2] + 1

    -- Jump to the results other than the symbol under the cursor, if any
    local function jump(list)
        local items = vim.tbl_filter(function(item)
            return not (item.filename == file and item.lnum == lnum
                and col >= item.col and col < (item.end_col or item.col + 1))
        end, list.items)
        if #items == 0 then return false end
        pick_location(items, 'Go to', function(item)
            local buf = vim.fn.bufadd(item.filename)
            vim.fn.bufload(buf)
            vim.bo[buf].buflisted = true
            vim.cmd("normal! m'") -- so <C-o> returns here
            vim.api.nvim_win_set_buf(0, buf)
            vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
            vim.cmd('normal! zvzz')
        end)
        return true
    end

    local function try_counterpart()
        find_in_counterpart(name, function(items)
            if vim.api.nvim_get_current_buf() ~= start_buf
                or not vim.deep_equal(vim.api.nvim_win_get_cursor(0), pos) then
                return -- the cursor moved on while waiting, don't jump anymore
            end
            -- clangd knows the file now, and is more exact than the name (overloads)
            vim.lsp.buf.definition({
                on_list = function(list)
                    if jump(list) or jump({ items = items }) then return end
                    vim.notify('No separate declaration or definition')
                end,
            })
        end)
    end

    vim.lsp.buf.definition({
        on_list = function(list)
            if jump(list) then return end
            vim.lsp.buf.declaration({
                on_list = function(decls)
                    if not jump(decls) then try_counterpart() end
                end,
            })
        end,
    })
end

-- This is where you enable features that only work
-- if there is a language server active in the file
local function set_lsp_keymaps(event)
    local opts = {buffer = event.buf}
    vim.keymap.set('n', 'K', '<cmd>lua vim.lsp.buf.hover()<cr>', opts)
    vim.keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<cr>', opts)
    vim.keymap.set('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<cr>', opts)
    vim.keymap.set('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<cr>', opts)
    vim.keymap.set('n', 'go', '<cmd>lua vim.lsp.buf.type_definition()<cr>', opts)
    vim.keymap.set('n', 'gr', '<cmd>lua vim.lsp.buf.references()<cr>', opts)
    vim.keymap.set('n', '<leader>gd', goto_definition, { buffer = event.buf, desc = 'Go to definition / declaration' })
    vim.keymap.set('n', '<leader>gp', peek_definition, { buffer = event.buf, desc = 'Peek definition' })
    vim.keymap.set('n', '<leader>gh', '<cmd>LspClangdSwitchSourceHeader<cr>', { buffer = event.buf, desc = 'Switch source/header' })
    vim.keymap.set('n', '<leader>fr', function()
        -- 'never': show the picker even when there is only one reference
        require('telescope.builtin').lsp_references({ jump_type = 'never' })
    end, { buffer = event.buf, desc = 'Telescope LSP references' })
    vim.keymap.set('n', 'gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', opts)
    vim.keymap.set('n', '<F2>', '<cmd>lua vim.lsp.buf.rename()<cr>', opts)
    vim.keymap.set({'n', 'x'}, '<F3>', '<cmd>lua vim.lsp.buf.format({async = true})<cr>', opts)
    vim.keymap.set('n', '<F4>', '<cmd>lua vim.lsp.buf.code_action()<cr>', opts)
end

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('lsp_keymaps', { clear = true }),
    desc = 'LSP actions',
    callback = set_lsp_keymaps,
})
-- Update buffers that are already attached when this file is sourced again
for _, client in ipairs(vim.lsp.get_clients()) do
    for buf in pairs(client.attached_buffers) do
        set_lsp_keymaps({ buf = buf })
    end
end

vim.keymap.set('n', 'gl', vim.diagnostic.open_float)
vim.diagnostic.config({
    virtual_text = true,  -- or false if it's too cluttered
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})
-- local lspconfig = require 'lspconfig'
-- lspconfig.clangd.setup {
--     cmd = {'clangd'}, -- Add more strings to the dictionary for addition command line args
-- 	capabilities = capabilities, 
-- 	on_attach = on_attach, 
-- }
vim.lsp.config("clangd", {
  flags = { 
	  cmd = {'clangd'}
  }
})
vim.lsp.enable({"clangd"})

local cmp = require('cmp')
cmp.setup({
    sources = {
        {name = 'nvim_lsp'},
    },
    snippet = {
        expand = function(args)
            -- You need Neovim v0.10 to use vim.snippet
            vim.snippet.expand(args.body)
        end,
    },
    mapping = cmp.mapping.preset.insert({
        -- Accept the selected entry (like <C-y>). If none is selected, Enter
        -- inserts a normal newline.
        ['<CR>'] = cmp.mapping.confirm({ select = false }),
        -- Accept the selected entry, or the first one if none is selected.
        -- With the menu closed, Tab falls through to supermaven.
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.confirm({ select = true })
            else
                fallback()
            end
        end, { 'i' }),
    }),
})
