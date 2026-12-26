-- Install lazy.nvim on first start
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Failed to clone lazy.nvim:\n" .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

-- Plugins load at startup unless they have a trigger such as `ft`.
-- Most of them are configured in after/plugin/.
require("lazy").setup({
    -- "feline-nvim/feline.nvim",
    "famiu/feline.nvim",

    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.8",
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- { "srcery-colors/srcery-vim", name = "srcery" },
    { "ellisonleao/gruvbox.nvim", name = "gruvbox", priority = 1000 },

    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master", -- the default branch (main) is an incompatible rewrite
        build = ":TSUpdate",
    },
    -- View images in buffers (needs kitty graphics and imagemagick)
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        opts = {
            image = { enabled = true },
        },
    },

    "mbbill/undotree",
    { "theprimeagen/harpoon", branch = "master" },

    "tpope/vim-fugitive",

    "neovim/nvim-lspconfig",
    "hrsh7th/nvim-cmp",
    "hrsh7th/cmp-nvim-lsp",
    "ray-x/lsp_signature.nvim",

    {
        "wassup05/fortran.nvim",
        ft = { "fortran" },
        opts = {
            opts = {
                enabled = true,
                path = "fortls",
                args = {
                    "--notify_init",
                    "--lowercase_intrinsics",
                    "--hover_signature",
                    "--hover_language=fortran",
                    "--use_signature_help",
                    "--enable_code_actions",
                },
                filetypes = { "fortran" },
                settings = {},
            },
            formatter_opts = {
                enabled = false,
                path = "fprettify",
                format_on_save = false,
                args = {
                    -- fprettify args go here exactly as you would pass them to fprettify
                },
            },
        },
        config = function(_, opts)
            require("fortran").setup(opts)
        end,
    },

    "stevearc/resession.nvim",

    {
        "supermaven-inc/supermaven-nvim",
        config = function()
            require("supermaven-nvim").setup({})
        end,
    },

    "mfussenegger/nvim-lint",
    {
        "kdheepak/lazygit.nvim",
        -- optional for floating window border decoration
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- -- Minuet AI
    -- {
    --     'milanglacier/minuet-ai.nvim',
    --     config = function()
    --         require('minuet').setup {
    --             provider = 'openai_fim_compatible',
    --             n_completions = 1, -- recommend for local model for resource saving
    --             -- I recommend beginning with a small context window size and incrementally
    --             -- expanding it, depending on your local computing power. A context window
    --             -- of 512, serves as an good starting point to estimate your computing
    --             -- power. Once you have a reliable estimate of your local computing power,
    --             -- you should adjust the context window to a larger value.
    --             context_window = 256,
    --             provider_options = {
    --                 openai_fim_compatible = {
    --                     -- For Windows users, TERM may not be present in environment variables.
    --                     -- Consider using APPDATA instead.
    --                     api_key = 'TERM',
    --                     name = 'Ollama',
    --                     end_point = 'http://localhost:11434/v1/completions',
    --                     model = 'qwen2.5-coder:1.5b',
    --                     optional = {
    --                         stream = true,
    --                         max_tokens = 56,
    --                         top_p = 0.9,
    --                     },
    --                 },
    --             },
    --             virtualtext = {
    --                 auto_trigger_ft = {'lua', 'tcl', 'fortran'},
    --                 keymap = {
    --                     -- accept whole completion
    --                     accept = '<A-a>',
    --                     -- accept one line
    --                     accept_line = '<A-A>',
    --                     -- accept n lines (prompts for number)
    --                     -- e.g. "A-z 2 CR" will accept 2 lines
    --                     accept_n_lines = '<A-z>',
    --                     -- Cycle to prev completion item, or manually invoke completion
    --                     prev = '<A-[>',
    --                     -- Cycle to next completion item, or manually invoke completion
    --                     next = '<A-]>',
    --                     dismiss = '<A-e>',
    --                 },
    --             },
    --         }
    --     end
    -- },
})
