-- Build hooks: must be defined before the first vim.pack.add() so they also
-- fire on a fresh install.
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
            if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
            vim.cmd("TSUpdate")
        end
    end,
})

-- 0 (needs the `tree-sitter` CLI: brew install tree-sitter-cli)
vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

-- Parsers to keep installed; add languages here. Already-installed ones are skipped.
require("nvim-treesitter").install({ "rust", "toml", "json", "yaml", "bash" })

-- 1
vim.pack.add({
    {src = "https://github.com/folke/tokyonight.nvim"},
})

require("tokyonight").setup({})

-- 2
vim.pack.add({
    { src = "https://github.com/mason-org/mason.nvim" },
})

require("mason").setup({})

-- 3 (icons must load before lualine and fzf-lua)
vim.pack.add({
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})

require("nvim-web-devicons").setup()

vim.pack.add({
    { src = "https://github.com/nvim-lualine/lualine.nvim" },
})

require('lualine').setup()

-- 4
vim.pack.add({
    { src = "https://github.com/ibhagwan/fzf-lua" },
})

local actions = require('fzf-lua.actions')
require('fzf-lua').setup({
    winopts = { backdrop = 85 },
    keymap = {
        builtin = {
            ["<C-f>"] = "preview-page-down",
            ["<C-b>"] = "preview-page-up",
            ["<C-p>"] = "toggle-preview",
        },
        fzf = {
            ["ctrl-a"] = "toggle-all",
            ["ctrl-t"] = "first",
            ["ctrl-g"] = "last",
            ["ctrl-d"] = "half-page-down",
            ["ctrl-u"] = "half-page-up",
        }
    },
    actions = {
        files = {
            ["ctrl-q"] = actions.file_sel_to_qf,
            ["ctrl-n"] = actions.toggle_ignore,
            ["ctrl-h"] = actions.toggle_hidden,
            ["enter"]  = actions.file_edit_or_qf,
        }
    }
})

-- 5
vim.pack.add({
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
})

require('blink.cmp').setup({
    fuzzy = { implementation = 'prefer_rust_with_warning' },
    signature = { enabled = true },
    keymap = {
        preset = "default",
        ["<C-space>"] = {},
        ["<C-p>"] = {},
        -- accept the highlighted item when the menu is open; otherwise a normal Tab
        ["<Tab>"] = { "select_and_accept", "fallback" },
        ["<S-Tab>"] = {},
        ["<C-y>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-n>"] = { "select_and_accept" },
        ["<C-k>"] = { "select_prev", "fallback" },
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-l>"] = { "snippet_forward", "fallback" },
        ["<C-h>"] = { "snippet_backward", "fallback" },
        -- ["<C-e>"] = { "hide" },
    },

    appearance = {
        nerd_font_variant = "normal",
    },

    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
        }
    },

    cmdline = {
        keymap = {
            preset = 'inherit',
            ['<Tab>'] = {}, -- keep Neovim's own Tab completion on the command line
            ['<CR>'] = { 'accept_and_enter', 'fallback' },
        },
    },

    sources = { default = { "lsp", "path", "snippets", "buffer" } }
})

-- 6 (debugging; configured in lua/dapconfig.lua, needs `:MasonInstall codelldb`)
vim.pack.add({
    { src = "https://github.com/mfussenegger/nvim-dap" },
    { src = "https://github.com/nvim-neotest/nvim-nio" },
    { src = "https://github.com/rcarriga/nvim-dap-ui" },
})

-- 7 (terminal panel along the bottom, toggled with Ctrl-\)
vim.pack.add({
    { src = "https://github.com/akinsho/toggleterm.nvim" },
})

require("toggleterm").setup({
    open_mapping = [[<C-\>]],
    direction = "horizontal",
    -- panel height: 30% of the screen
    size = function() return math.floor(vim.o.lines * 0.3) end,
    float_opts = { border = "rounded" },
})

-- 8 (auto-close brackets and quotes)
vim.pack.add({
    { src = "https://github.com/windwp/nvim-autopairs" },
})

require("nvim-autopairs").setup({})
