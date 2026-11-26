vim.lsp.enable({
  "rust-analyzer",
  "lua_ls",
})

vim.diagnostic.config({ virtual_text = true })

-- Inlay hints (inferred types, parameter names) for every server that supports them
vim.lsp.inlay_hint.enable(true)
