-- nvim by toilavinh.dev
-- requires: neovim >= 0.11, git, ripgrep, a nerd font

-- global ---------------------------------------------------------------
vim.g.mapleader = " "                                     -- leader key = space
vim.g.maplocalleader = " "                                -- local leader key = space

-- options --------------------------------------------------------------
vim.opt.number = true                                     -- show line numbers
vim.opt.relativenumber = false                            -- absolute numbers only
vim.opt.cursorline = true                                 -- highlight current line
vim.opt.signcolumn = "yes"                                -- always show sign column (no layout jump)
vim.opt.termguicolors = true                              -- 24-bit colors
vim.opt.mouse = "a"                                       -- enable mouse in all modes
vim.opt.clipboard = "unnamedplus"                         -- use system clipboard
vim.opt.undofile = true                                   -- persistent undo across sessions
vim.opt.ignorecase = true                                 -- case-insensitive search
vim.opt.smartcase = true                                  -- ...unless pattern has uppercase
vim.opt.expandtab = true                                  -- tab -> spaces
vim.opt.shiftwidth = 2                                    -- indent width
vim.opt.tabstop = 2                                       -- tab display width
vim.opt.smartindent = true                                -- auto indent new lines
vim.opt.wrap = false                                      -- no line wrapping
vim.opt.scrolloff = 8                                     -- keep 8 lines above/below cursor
vim.opt.splitright = true                                 -- vertical split opens on the right
vim.opt.splitbelow = true                                 -- horizontal split opens below
vim.opt.updatetime = 250                                  -- faster cursor hold / diagnostics
vim.opt.completeopt = { "menu", "menuone", "noselect" }   -- completion popup behavior
vim.opt.fillchars:append({ eob = " " })                   -- hide ~ on empty lines

-- keymap ---------------------------------------------------------------
vim.keymap.set("n", "<leader>q", "<cmd>q<CR>", { desc = "quit" })
vim.keymap.set("n", "<leader>w", "<cmd>w<CR>", { desc = "file-save" })
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "window-left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "window-down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "window-up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "window-right" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "search-highlight-clear" })
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "prev-buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>", { desc = "next-buffer" })
vim.keymap.set("n", "<leader>bd", function()
  local cur = vim.api.nvim_get_current_buf()
  if #vim.fn.getbufinfo({ buflisted = 1 }) > 1 then
    vim.cmd("bprevious")
  else
    vim.cmd("enew")
  end
  vim.api.nvim_buf_delete(cur, { force = false })
end, { desc = "buffer-close-current" })
vim.keymap.set("n", "<leader>bad", "<cmd>bdelete<CR>", { desc = "buffer-all-delete" })
vim.keymap.set("n", "<leader>baD", "<cmd>bdelete!<CR>", { desc = "buffer-all-delete-force" })
vim.keymap.set("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted then
      vim.api.nvim_buf_delete(buf, { force = false })
    end
  end
end, { desc = "buffer-delete-others" })
vim.keymap.set("n", "<leader>L", "<cmd>Lazy<CR>", { desc = "lazyvim" })

-- lazy.nvim ------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { import = "plugins" },
})
