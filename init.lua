-- config first: sets <leader> and options before any plugin or keymap loads
require("config")
require("plugins")
require("keymap")
require("lsp")
require("dapconfig")
require("autocmd")

vim.cmd.colorscheme "tokyonight"
