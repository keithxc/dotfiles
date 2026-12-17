-- Mac-style Super/Command (<D-*>) bindings and VS Code navigation keys.
-- Requires a terminal supporting the kitty keyboard protocol (e.g. Konsole,
-- Kitty, Ghostty, WezTerm, iTerm2) for <D-*> keys to arrive intact.

local map = vim.keymap.set

vim.opt.title = true
vim.opt.titlestring = "%t : nvim"

local function paste()
  vim.api.nvim_paste(vim.fn.getreg("+"), true, -1)
end

-- Copy/cut full line when nothing is selected (matches VS Code behavior).
map("n", "<D-c>", '"+yy', { desc = "Copy line" })
map("x", "<D-c>", '"+y', { desc = "Copy selection" })
map("n", "<D-x>", '"+dd', { desc = "Cut line" })
map("x", "<D-x>", '"+d', { desc = "Cut selection" })
map({ "n", "x" }, "<D-v>", '"+P', { desc = "Paste" })
map({ "i", "c", "t" }, "<D-v>", paste, { desc = "Paste" })
map("n", "<D-z>", "u", { desc = "Undo" })
map("i", "<D-z>", "<C-o>u", { desc = "Undo" })
map("x", "<D-z>", "<Esc>u", { desc = "Undo" })
for _, k in ipairs({ "<D-S-z>", "<D-Z>" }) do
  map("n", k, "<C-r>", { desc = "Redo" })
  map("i", k, "<C-o><C-r>", { desc = "Redo" })
end
map("n", "<D-a>", "ggVG", { desc = "Select all" })
map("i", "<D-a>", "<Esc>ggVG", { desc = "Select all" })
map({ "n", "i", "x" }, "<D-s>", "<cmd>update<cr><Esc>", { desc = "Save" })
map("n", "<D-w>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.bufdelete()
  else
    vim.cmd("bdelete")
  end
end, { desc = "Close buffer" })
map("t", "<D-w>", "<cmd>close<cr>", { desc = "Hide terminal panel" })

-- VS Code navigation shortcuts that coexist cleanly with Vim defaults.
map("n", "<C-p>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.picker.smart()
  end
end, { desc = "Find files" })
map("n", "<C-b>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.explorer()
  end
end, { desc = "File explorer" })
map("n", "<C-t>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.picker.lsp_workspace_symbols()
  end
end, { desc = "Workspace symbols" })
map("n", "<F12>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.picker.lsp_definitions()
  else
    vim.lsp.buf.definition()
  end
end, { desc = "Go to definition" })
map("n", "<S-F12>", function()
  local ok_snacks, Snacks = pcall(require, "snacks")
  if ok_snacks then
    Snacks.picker.lsp_references()
  else
    vim.lsp.buf.references()
  end
end, { desc = "References" })
map("n", "<F2>", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "x" }, "<C-.>", vim.lsp.buf.code_action, { desc = "Quick fix / code action" })
map("n", "<F9>", function()
  local ok_dap, dap = pcall(require, "dap")
  if ok_dap then
    dap.toggle_breakpoint()
  end
end, { desc = "Toggle breakpoint" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment (line)" })
map("x", "<C-/>", "gc", { remap = true, desc = "Toggle comment (selection)" })
map("i", "<C-/>", "<C-o>gcc", { remap = true, desc = "Toggle comment (line)" })
map("n", "<A-Left>", "<C-o>", { desc = "Jump back" })
map("n", "<A-Right>", "<C-i>", { desc = "Jump forward" })
map("n", "<A-Up>", "<cmd>move .-2<cr>==", { desc = "Move line up" })
map("n", "<A-Down>", "<cmd>move .+1<cr>==", { desc = "Move line down" })
map("x", "<A-Up>", ":move '<-2<cr>gv=gv", { desc = "Move selection up" })
map("x", "<A-Down>", ":move '>+1<cr>gv=gv", { desc = "Move selection down" })
