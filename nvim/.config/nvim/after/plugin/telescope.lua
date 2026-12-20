local builtin = require('telescope.builtin')
local actions = require('telescope.actions')
vim.keymap.set('n', '<leader>pf', function() builtin.find_files({cwd = vim.fn.expand("%:p:h")}) end, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', function() builtin.live_grep({cwd = vim.fn.expand("%:p:h")}) end, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fs', builtin.grep_string, { desc = 'Telescope grep string' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })

require('telescope').setup{
    defaults = {
        mappings = {
            -- <Esc> and <C-c> close the picker right away instead of switching to normal mode first
            i = {
                ["<C-j>"] = actions.move_selection_next,
                ["<C-k>"] = actions.move_selection_previous,
                ["<Esc>"] = actions.close,
                ["<C-c>"] = actions.close,
            },
            n = {
                ["<C-j>"] = actions.move_selection_next,
                ["<C-k>"] = actions.move_selection_previous,
                ["<C-c>"] = actions.close,
            },
        },
        file_ignore_patterns = {
            "%.jpg", "%.jpeg", "%.png", "%.gif",  -- ignore image files
            "%.aseprite", 
            "%.lib", "%.dll", "%.exe",
            "%.lock", "%.tbc", "%.tcl~", "%.tcl#"
        },
    }
}
