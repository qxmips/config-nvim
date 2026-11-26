local ag = vim.api.nvim_create_augroup

local highlight_group = ag('YankHighlight', { clear = true })

vim.api.nvim_create_autocmd('TextYankPost', {
    pattern = '*',
    callback = function()
        vim.hl.on_yank({ timeout = 170 })
    end,
    group = highlight_group,
})

-- Start treesitter highlighting for any filetype that has a parser installed
vim.api.nvim_create_autocmd('FileType', {
    group = ag('TreesitterStart', { clear = true }),
    callback = function(ev)
        pcall(vim.treesitter.start, ev.buf)
    end,
})
