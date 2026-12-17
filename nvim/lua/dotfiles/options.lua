-- Core Neovim options, file reload, per-host colorscheme persistence, and
-- window/quit ergonomics.

local M = {}

local o = vim.opt
o.number = true
o.relativenumber = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 5
o.splitright = true
o.splitbelow = true
o.termguicolors = true
o.updatetime = 300
o.timeoutlen = 400
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
-- Default indentation; vim-sleuth and .editorconfig override per project.
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.colorcolumn = "81"

-- Automatically reload buffers modified externally (e.g., by AI agents) when
-- the buffer has no local unsaved changes.
o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("silent! checktime")
    end
  end,
})

-- Colorscheme: `<Space>fc` live-previews and saves the selection in local state
-- so each machine can keep its own preference without editing tracked files.
local default_colorscheme = "tokyonight-night"
M.colorscheme_file = vim.fn.stdpath("state") .. "/colorscheme"
do
  local ok, lines = pcall(vim.fn.readfile, M.colorscheme_file)
  local saved = ok and lines[1] or nil
  if not (saved and pcall(vim.cmd.colorscheme, saved)) then
    pcall(vim.cmd.colorscheme, default_colorscheme)
  end
end

local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window" })
map("n", "<leader>Q", "<cmd>confirm qall<cr>", { desc = "Quit Neovim (prompt if unsaved)" })

-- Close auxiliary sidebars (explorer, outline, terminal) automatically when
-- quitting the last normal file window in the current tabpage.
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    local wins = vim.api.nvim_tabpage_list_wins(0)
    for _, w in ipairs(wins) do
      local buf = vim.api.nvim_win_get_buf(w)
      if w ~= cur and vim.api.nvim_win_get_config(w).relative == "" and vim.bo[buf].buftype == "" then
        return
      end
    end
    for _, w in ipairs(wins) do
      if w ~= cur then
        pcall(vim.api.nvim_win_close, w, true)
      end
    end
  end,
})

map("t", "<C-q>", [[<C-\><C-n>]], { desc = "Terminal to normal mode" })
for _, k in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. k .. ">", "<C-w>" .. k)
end

return M
