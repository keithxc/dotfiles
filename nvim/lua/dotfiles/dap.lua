-- Debugging: native gdb DAP (`gdb -i dap`), supporting local launch and
-- remote gdbserver/openocd attach.

local ok_dap, dap = pcall(require, "dap")
if not ok_dap then
  return
end

local map = vim.keymap.set
local ok_ui, dapui = pcall(require, "dapui")
if ok_ui then
  dapui.setup()
  dap.listeners.after.event_initialized.dapui = function() dapui.open() end
  dap.listeners.before.event_terminated.dapui = function() dapui.close() end
  dap.listeners.before.event_exited.dapui = function() dapui.close() end
  map("n", "<leader>du", dapui.toggle, { desc = "Toggle debug UI" })
end

-- Override for cross-debugging, e.g. `NVIM_GDB=arm-none-eabi-gdb nvim`.
local gdb = vim.env.NVIM_GDB or "gdb"
dap.adapters.gdb = {
  type = "executable",
  command = gdb,
  args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
}

local function ask_program()
  return vim.fn.input("Executable / ELF: ", vim.fn.getcwd() .. "/", "file")
end

dap.configurations.c = {
  {
    name = "Launch local binary",
    type = "gdb",
    request = "launch",
    program = ask_program,
    cwd = "${workspaceFolder}",
  },
  {
    name = "Attach to gdbserver / openocd",
    type = "gdb",
    request = "attach",
    program = ask_program,
    target = function()
      return vim.fn.input("target remote: ", "localhost:3333")
    end,
    cwd = "${workspaceFolder}",
  },
}
dap.configurations.cpp = dap.configurations.c

map("n", "<F5>", dap.continue, { desc = "Debug: continue / start" })
map("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
map("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
map("n", "<S-F11>", dap.step_out, { desc = "Debug: step out" })
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>dc", dap.continue, { desc = "Continue / start" })
map("n", "<leader>dq", dap.terminate, { desc = "Terminate debug session" })
