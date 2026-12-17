-- Editing & workflow plugins: AI agents, diffview, grug-far, persistence,
-- render-markdown, flash, and hex.

local map = vim.keymap.set

-- AI agents:
--   * Claude Code via claudecode.nvim IDE protocol (shared selection, diagnostics, diff review).
--   * Codex in a right-hand snacks terminal (autoread refreshes modified buffers).
local ok_claude, claudecode = pcall(require, "claudecode")
if ok_claude then
  claudecode.setup({
    terminal = { provider = "snacks", split_side = "right", split_width_percentage = 0.40 },
  })
  map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude Code" })
  map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude Code" })
  map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Add current file to context" })
  map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection" })
  map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept diff" })
  map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Deny diff" })
end

local ok_snacks, Snacks = pcall(require, "snacks")
if ok_snacks then
  map("n", "<leader>ax", function()
    Snacks.terminal("codex", { win = { position = "right", width = 0.40 } })
  end, { desc = "Toggle Codex terminal" })
end

-- Diffview: side-by-side git diff and file/repo commit history.
local ok_diffview, diffview = pcall(require, "diffview")
if ok_diffview then
  diffview.setup()
  map("n", "<leader>gd", function()
    if next(require("diffview.lib").views) then
      vim.cmd("DiffviewClose")
    else
      vim.cmd("DiffviewOpen")
    end
  end, { desc = "Toggle Diffview" })
  map("n", "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", { desc = "Current file history" })
  map("n", "<leader>gF", "<cmd>DiffviewFileHistory<cr>", { desc = "Repository history" })
end

-- Grug-far: project-wide search and replace with live preview.
local ok_grug, grug = pcall(require, "grug-far")
if ok_grug then
  grug.setup()
  map("n", "<leader>fR", function()
    grug.open({ prefills = { search = vim.fn.expand("<cword>") } })
  end, { desc = "Search and replace (word)" })
  map("x", "<leader>fR", function()
    grug.with_visual_selection()
  end, { desc = "Search and replace (selection)" })
end

-- Persistence: automatic per-directory sessions (terminals intentionally excluded).
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "help", "tabpages", "winsize" }
local ok_persist, persistence = pcall(require, "persistence")
if ok_persist then
  persistence.setup()
  map("n", "<leader>Ss", function() persistence.load() end, { desc = "Restore directory session" })
  map("n", "<leader>Sl", function() persistence.load({ last = true }) end, { desc = "Restore last session" })
  map("n", "<leader>Sf", function() persistence.select() end, { desc = "Select session" })
  map("n", "<leader>Sd", function() persistence.stop() end, { desc = "Skip saving session on exit" })
end

-- Render-markdown: render headings/tables/code blocks in normal mode.
local ok_md, render_md = pcall(require, "render-markdown")
if ok_md then
  render_md.setup({ completions = { blink = { enabled = true } } })
  map("n", "<leader>um", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle Markdown rendering" })
end

-- Flash: label jump (`s`) and treesitter block selection (`S`).
local ok_flash, flash = pcall(require, "flash")
if ok_flash then
  flash.setup()
  map({ "n", "x", "o" }, "s", function() flash.jump() end, { desc = "Flash jump" })
  map({ "n", "x", "o" }, "S", function() flash.treesitter() end, { desc = "Flash treesitter" })
end

-- Hex: automatic hex view for binary files (requires `xxd`).
local ok_hex, hex = pcall(require, "hex")
if ok_hex then
  hex.setup()
  map("n", "<leader>ux", "<cmd>HexToggle<cr>", { desc = "Toggle hex view" })
end
