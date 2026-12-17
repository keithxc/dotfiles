-- UI plugins: mini.nvim, lualine, gitsigns, snacks, which-key, and aerial.

local options = require("dotfiles.options")
local map = vim.keymap.set

local ok_icons, mini_icons = pcall(require, "mini.icons")
if ok_icons then
  mini_icons.setup()
  mini_icons.mock_nvim_web_devicons()
end

-- Move surround mappings to `gs*` so `s` stays free for flash.nvim jumps.
local ok_surround, mini_surround = pcall(require, "mini.surround")
if ok_surround then
  mini_surround.setup({
    mappings = {
      add = "gsa",
      delete = "gsd",
      find = "gsf",
      find_left = "gsF",
      highlight = "gsh",
      replace = "gsr",
      update_n_lines = "gsn",
    },
  })
end

local ok_pairs, mini_pairs = pcall(require, "mini.pairs")
if ok_pairs then
  mini_pairs.setup()
end

local ok_lualine, lualine = pcall(require, "lualine")
if ok_lualine then
  lualine.setup({ options = { globalstatus = true } })
end

local ok_gitsigns, gitsigns = pcall(require, "gitsigns")
if ok_gitsigns then
  gitsigns.setup()
end

local ok_snacks, Snacks = pcall(require, "snacks")
if ok_snacks then
  Snacks.setup({
    bigfile = { enabled = true },
    picker = { enabled = true },
    explorer = { enabled = true },
    terminal = { enabled = true },
    notifier = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    lazygit = { enabled = true },
  })
end

local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
  wk.setup({ preset = "modern" })
  wk.add({
    { "<leader>f", group = "Find" },
    { "<leader>g", group = "Git" },
    { "<leader>c", group = "Code" },
    { "<leader>d", group = "Debug" },
    { "<leader>a", group = "AI" },
    { "<leader>S", group = "Session" },
    { "<leader>u", group = "Toggle" },
    { "gs", group = "Surround" },
  })
end

local ok_aerial, aerial = pcall(require, "aerial")
if ok_aerial then
  -- Outline: C/C++ via clangd, Markdown headings via aerial's built-in backend.
  aerial.setup({
    backends = { "lsp", "treesitter", "markdown", "man" },
    layout = { default_direction = "right", min_width = 30 },
    show_guides = true,
  })
  map("n", "<leader>fs", function() aerial.snacks_picker() end, { desc = "Outline symbols" })
  map("n", "<leader>o", "<cmd>AerialToggle<cr>", { desc = "Outline sidebar" })
end

if ok_snacks then
  map("n", "<leader><space>", function() Snacks.picker.smart() end, { desc = "Smart find files" })
  map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
  map("n", "<leader>fg", function() Snacks.picker.grep() end, { desc = "Live grep" })
  map({ "n", "x" }, "<leader>fw", function() Snacks.picker.grep_word() end, { desc = "Grep word / selection" })
  map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
  map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Recent files" })
  map("n", "<leader>fS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Workspace symbols" })
  map("n", "<leader>fd", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
  map("n", "<leader>fh", function() Snacks.picker.help() end, { desc = "Help tags" })
  map("n", "<leader>fc", function()
    Snacks.picker.colorschemes({
      -- Persist selection to local state only when confirmed with <CR>.
      confirm = function(picker, item)
        picker:close()
        if not item then
          return
        end
        picker.preview.state.colorscheme = nil
        vim.schedule(function()
          vim.cmd.colorscheme(item.text)
          vim.fn.writefile({ item.text }, options.colorscheme_file)
          vim.notify("Colorscheme saved: " .. item.text)
        end)
      end,
    })
  end, { desc = "Colorscheme (persisted locally)" })
  map("n", "<leader>e", function() Snacks.explorer() end, { desc = "File explorer" })
  map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "Lazygit" })
  map("n", "<leader>gb", function() Snacks.picker.git_log_line() end, { desc = "Git log for line" })
  map({ "n", "t" }, "<C-`>", function() Snacks.terminal() end, { desc = "Floating terminal" })
end

if ok_gitsigns then
  map("n", "<leader>gh", "<cmd>Gitsigns preview_hunk<cr>", { desc = "Preview hunk" })
  map("n", "<leader>gr", "<cmd>Gitsigns reset_hunk<cr>", { desc = "Reset hunk" })
  map("n", "]h", "<cmd>Gitsigns next_hunk<cr>", { desc = "Next hunk" })
  map("n", "[h", "<cmd>Gitsigns prev_hunk<cr>", { desc = "Previous hunk" })
end
