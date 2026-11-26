-- Debugging: nvim-dap + codelldb (Rust) + nvim-dap-ui
local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- Open the panes when a session starts
dap.listeners.before.attach.dapui_config = function() dapui.open() end
dap.listeners.before.launch.dapui_config = function() dapui.open() end
-- The panes stay open after the program ends so its output in the console
-- remains readable; close them with <leader>du.
dap.listeners.after.event_exited.notify_exit = function(_, body)
    vim.notify(("Debug: program exited with code %d (output is in the console pane; <Space>du closes the panes)")
        :format(body and body.exitCode or -1))
end

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticError" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "CursorLine" })

-- codelldb is installed by Mason, whose bin directory is on Neovim's PATH
dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = {
        command = "codelldb",
        args = { "--port", "${port}" },
    },
}

-- Run `cargo build` in the crate of the current file and return the binary to debug.
-- If the build produces several binaries, ask which one.
local function cargo_binary()
    local root = vim.fs.root(0, "Cargo.toml")
    if not root then
        vim.notify("Debug: no Cargo.toml found above this file", vim.log.levels.ERROR)
        return dap.ABORT
    end

    -- Build in the background so Neovim stays responsive; nvim-dap calls this
    -- function inside a coroutine, which is resumed when cargo finishes.
    vim.notify("Debug: running cargo build, the session starts when it finishes…")
    local co = coroutine.running()
    vim.system(
        { "cargo", "build", "--message-format=json" },
        { cwd = root, text = true },
        vim.schedule_wrap(function(res) coroutine.resume(co, res) end)
    )
    local result = coroutine.yield()
    if result.code ~= 0 then
        vim.notify("Debug: cargo build failed\n" .. (result.stderr or ""), vim.log.levels.ERROR)
        return dap.ABORT
    end

    local binaries = {}
    for line in vim.gsplit(result.stdout or "", "\n", { trimempty = true }) do
        local ok, msg = pcall(vim.json.decode, line)
        if ok and type(msg) == "table" and msg.reason == "compiler-artifact"
            and type(msg.executable) == "string"
            and vim.tbl_contains(msg.target.kind, "bin") then
            table.insert(binaries, msg.executable)
        end
    end

    if #binaries == 0 then
        vim.notify("Debug: this crate builds no binary", vim.log.levels.ERROR)
        return dap.ABORT
    elseif #binaries == 1 then
        vim.notify("Debug: build finished, launching " .. vim.fs.basename(binaries[1]))
        return binaries[1]
    end

    vim.ui.select(binaries, { prompt = "Binary to debug" }, function(choice)
        coroutine.resume(co, choice or dap.ABORT)
    end)
    return coroutine.yield()
end

local function rust_config(args)
    return {
        name = "Debug binary (cargo build)",
        type = "codelldb",
        request = "launch",
        program = cargo_binary,
        args = args,
        cwd = function() return vim.fs.root(0, "Cargo.toml") or vim.fn.getcwd() end,
        stopOnEntry = false,
    }
end

-- Exactly one entry, so starting a session never asks which configuration to use
dap.configurations.rust = { rust_config() }

local M = {}

-- Start a session after prompting for program arguments
function M.run_with_args()
    local input = vim.fn.input("Program arguments: ")
    dap.run(rust_config(vim.split(input, " ", { trimempty = true })))
end

return M
