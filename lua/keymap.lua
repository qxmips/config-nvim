vim.keymap.set("n", "<leader>e", "<Cmd>Explore<CR>")

local fzf = require("fzf-lua")

vim.keymap.set("n", "<leader><leader>", fzf.files)
vim.keymap.set("n", "<leader>/", fzf.live_grep)


vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "LSP: go to definition" })
vim.keymap.set("n", "<leader>fo", vim.lsp.buf.format, { desc = "LSP: format buffer" })
vim.keymap.set("n", "<leader>h", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "LSP: toggle inlay hints" })

-- Debugging (nvim-dap). F-keys mirror the leader keys; on a Mac laptop they need `fn`.
local function dap(method)
    return function() require("dap")[method]() end
end

vim.keymap.set("n", "<leader>b", dap("toggle_breakpoint"), { desc = "Debug: toggle breakpoint" })
vim.keymap.set("n", "<leader>dc", dap("continue"), { desc = "Debug: start / continue" })
vim.keymap.set("n", "<leader>da", function() require("dapconfig").run_with_args() end, { desc = "Debug: start with program arguments" })
vim.keymap.set("n", "<leader>dn", dap("step_over"), { desc = "Debug: step over (next)" })
vim.keymap.set("n", "<leader>di", dap("step_into"), { desc = "Debug: step into" })
vim.keymap.set("n", "<leader>do", dap("step_out"), { desc = "Debug: step out" })
vim.keymap.set("n", "<leader>dr", dap("run_to_cursor"), { desc = "Debug: run to cursor" })
vim.keymap.set("n", "<leader>dt", dap("terminate"), { desc = "Debug: terminate" })
vim.keymap.set("n", "<leader>dx", dap("clear_breakpoints"), { desc = "Debug: clear all breakpoints" })
vim.keymap.set("n", "<leader>du", function() require("dapui").toggle() end, { desc = "Debug: toggle panes" })
vim.keymap.set({ "n", "v" }, "<leader>dk", function() require("dapui").eval() end, { desc = "Debug: evaluate under cursor" })
vim.keymap.set("n", "<F5>", dap("continue"), { desc = "Debug: start / continue" })
vim.keymap.set("n", "<F10>", dap("step_over"), { desc = "Debug: step over" })
vim.keymap.set("n", "<F11>", dap("step_into"), { desc = "Debug: step into" })
vim.keymap.set("n", "<F12>", dap("step_out"), { desc = "Debug: step out" })

-- Run the current file's Cargo project in a terminal split, whatever Neovim's
-- working directory is. Saves the buffer first so cargo builds what you see.
local function cargo_run(args)
    local root = vim.fs.root(0, "Cargo.toml")
    if not root then
        vim.notify("No Cargo.toml found above this file", vim.log.levels.ERROR)
        return
    end
    vim.cmd("silent! update")
    local cmd = { "cargo", "run" }
    if args and #args > 0 then
        table.insert(cmd, "--")
        vim.list_extend(cmd, args)
    end
    vim.cmd("botright 12new")
    vim.fn.jobstart(cmd, { term = true, cwd = root })
end

vim.keymap.set("n", "<leader>r", function() cargo_run() end, { desc = "Cargo: run" })
vim.keymap.set("n", "<leader>R", function()
    cargo_run(vim.split(vim.fn.input("Program arguments: "), " ", { trimempty = true }))
end, { desc = "Cargo: run with arguments" })

-- Keep the selection after indenting in visual mode, so > and < can be repeated
vim.keymap.set("x", ">", ">gv", { desc = "Indent and keep selection" })
vim.keymap.set("x", "<", "<gv", { desc = "Unindent and keep selection" })

-- Terminal: double Esc leaves terminal mode (so you can scroll and copy output)
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal: back to normal mode" })

-- Terminal: open one more terminal side by side in the bottom panel
vim.keymap.set("n", "<leader>ts", function()
    local next_id = #require("toggleterm.terminal").get_all(true) + 1
    vim.cmd(next_id .. "ToggleTerm")
end, { desc = "Terminal: split (new terminal beside the others)" })

-- Terminal: reset the panel to its default height (30% of the screen, as in plugins.lua)
vim.keymap.set("n", "<leader>t=", function()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "toggleterm" then
            vim.api.nvim_win_set_height(win, math.floor(vim.o.lines * 0.3))
        end
    end
    vim.cmd("wincmd =") -- even out the widths of side-by-side terminals
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "toggleterm" then
            vim.api.nvim_win_set_height(win, math.floor(vim.o.lines * 0.3))
            break
        end
    end
end, { desc = "Terminal: reset panel size" })

-- Terminal: open (or re-point) the terminal in the directory netrw is showing,
-- or in the current file's directory when used from a file
vim.keymap.set("n", "<leader>td", function()
    local dir = vim.b.netrw_curdir or vim.fn.expand("%:p:h")
    if dir == "" or vim.fn.isdirectory(dir) == 0 then
        vim.notify("No directory for this buffer", vim.log.levels.WARN)
        return
    end
    local term = require("toggleterm.terminal").get(1)
    if term then
        if not term:is_open() then term:open() end
        term:change_dir(dir)
        term:focus()
    else
        require("toggleterm").toggle(1, nil, dir)
    end
end, { desc = "Terminal: open in this directory" })
