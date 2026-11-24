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
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  { "lewis6991/gitsigns.nvim", opts = {} },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "auto",
        transparent_background = true,
        term_colors = true,
        integrations = {
          which_key = true,
          gitsigns = true,
          treesitter = true,
          telescope = { enabled = true },
          mason = true,
        },
      })
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  {
    "echasnovski/mini.statusline",
    version = false,
    event = "VeryLazy",
    opts = {},
  },
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        view = { side = "left", width = 45 },
        renderer = { group_empty = true },
        filters = { dotfiles = false },
        git = { ignore = false },
      })
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          require("nvim-tree.api").tree.open()
          vim.cmd("wincmd p")
        end,
      })
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "tree-toogle" })
      vim.keymap.set("n", "<leader>E", "<cmd>NvimTreeFindFile<CR>", { desc = "tree-reveal" })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons", },
    config = function()
      require("telescope").setup({
        defaults = {
          sorting_strategy = "ascending",
          layout_config = {
            horizontal = {
              prompt_position = "top",
              preview_width = 0.55,
            },
          },
          path_display = { "smart" },
          file_ignore_patterns = {
            "%.git/",
            "node_modules/",
            "bin/",
            "obj/",
          },
        },
        pickers = {
          find_files = {
            hidden = true,
          },
          buffers = {
            sort_mru = true,
            ignore_current_buffer = true,
          },
        },
      })
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "find-files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "live-grep" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "buffers" })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })
      require("nvim-treesitter").install({
        "lua", "vim", "vimdoc",
        "bash",
        "json", "yaml", "toml",
        "markdown", "markdown_inline",
        "c_sharp",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local buf = args.buf
          local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
          if not lang then
            return
          end
          local max_filesize = 100 * 1024
          local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
          if ok and stats and stats.size > max_filesize then
            return
          end
          if pcall(vim.treesitter.start, buf, lang) then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
})
