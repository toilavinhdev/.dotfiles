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
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  -- layout
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    opts = {
      view = { side = "left", width = 45 },
      renderer = { group_empty = true },
      filters = { dotfiles = false },
      git = { ignore = false },
    },
    init = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          vim.cmd("NvimTreeOpen")
          if #vim.fn.getwininfo() > 1 then vim.cmd("wincmd p") end
        end,
      })
    end,
    keys = {
      { "<leader>e", mode = { "n" }, "<cmd>NvimTreeToggle<CR>", desc = "tree-toggle" },
      { "<leader>E", mode = { "n" }, "<cmd>NvimTreeFindFile<CR>", desc = "tree-reveal" },
    },
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons", },
    opts = {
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
    },
    keys = {
      { "<leader>ff", mode = { "n" }, function() require("telescope.builtin").find_files() end, desc = "find-files" },
      { "<leader>fg", mode = { "n" }, function() require("telescope.builtin").live_grep() end, desc = "live-grep" },
      { "<leader>fb", mode = { "n" }, function() require("telescope.builtin").buffers() end, desc = "buffers" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      current_line_blame = true,
      current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        delay = 300,
        ignore_whitespace = false,
        use_focus = true,
        virt_text_priority = 100,
      },
      current_line_blame_formatter = ' <author> • <author_time:%R> • <summary>',
    },
  },
  {
    "nvim-mini/mini.statusline",
    event = "VeryLazy",
    opts = {},
  },
  {
    "nvim-mini/mini.tabline",
    version = false,
    opts = {
      show_icons = true,
      set_vim_settings = false,
    },
    config = function(_, opts)
      require("mini.tabline").setup(opts)
      vim.opt.showtabline = 0
      vim.opt.laststatus = 3
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "TextChanged", "TextChangedI", "WinEnter" }, {
        callback = function()
          if vim.bo.buftype == "" and vim.bo.filetype ~= "NvimTree" then
            vim.opt_local.winbar = "%!v:lua.MiniTabline.make_tabline_string()"
          else
            vim.opt_local.winbar = nil
          end
        end,
      })
    end,
  },
  {
    "nvim-mini/mini.cmdline",
    version = false,
    opts = {
      autocomplete = {
        enable = true,
        delay = 0
      }
    },
  },
  -- colorful
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    lazy = false,
    build = ":TSUpdate",
    main = "nvim-treesitter.configs",
    opts = {
      ensure_installed = {
        "lua", "vim", "vimdoc", "query", "bash",
        "json", "yaml", "toml", "markdown", "markdown_inline",
        "c_sharp", "c",
      },
      sync_install = false,
      auto_install = false,
      highlight = { enable = true },
      indent = { enable = true },
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "auto",
      transparent_background = true,
      float = {
        transparent = true,
        solid = true,
      },
      term_colors = true,
      dim_inactive = {
        enabled = false,
        shade = "dark",
        percentage = 0.15,
      },
      integrations = {
        cmp = true,
        which_key = true,
        gitsigns = true,
        treesitter = true,
        telescope = { enabled = true },
        mason = true,
        mini = {
            enabled = true,
            indentscope_color = "",
        },
      },
      custom_highlights = function(colors)
        return {
          MiniTablineCurrent = { fg = colors.text, bg = colors.surface0, bold = true, style = {} },
          MiniTablineVisible = { fg = colors.subtext0, bg = "none", style = {} },
          MiniTablineHidden = { fg = colors.overlay0, bg = "none", style = {} },
          MiniTablineFill = { bg = "none" },
          TabLineFill = { bg = "none" },
          MiniTablineModifiedCurrent = { fg = colors.yellow, bg = colors.surface0, bold = true, style = {} },
          MiniTablineModifiedHidden = { fg = colors.yellow, bg = "none", style = {} },
          StatusLine = { fg = colors.text, bg = "none" },
          StatusLineNC = { fg = colors.overlay0, bg = "none" },
          MiniStatuslineFilename = { fg = colors.text, bg = "none" },
          MiniStatuslineDevinfo = { fg = colors.subtext1, bg = "none" },
          MiniStatuslineFileinfo = { fg = colors.subtext1, bg = "none" },
          MiniStatuslineInactive = { fg = colors.overlay0, bg = "none" },
          NvimTreeStatusLine = { fg = colors.text, bg = "none" },
          NvimTreeStatusLineNC = { fg = colors.overlay0, bg = "none" },
        }
      end,
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  {
    "NvChad/nvim-colorizer.lua",
    opts = {
      user_default_options = {
        mode = "background",
        names = false,
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {}
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {},
  },
  -- utilities
  {
    "folke/trouble.nvim",
    opts = {},
    cmd = "Trouble",
    keys = {
      { "<leader>xx", mode = { "n" }, "<cmd>Trouble diagnostics toggle<cr>", desc = "trouble-diagnostics", },
      { "<leader>xX", mode = { "n" }, "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "trouble-diagnostics-buffer", },
      { "<leader>cs", mode = { "n" }, "<cmd>Trouble symbols toggle focus=false<cr>", desc = "trouble-symbols", },
      { "<leader>cl", mode = { "n" }, "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "trouble-lsp-definitions-references", },
      { "<leader>xL", mode = { "n" }, "<cmd>Trouble loclist toggle<cr>", desc = "trouble-location-list", },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "trouble-quickfix-list", },
    },
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "<leader>fs", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "flash" },
      { "<leader>fS", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "flash-treesitter" },
      { "<leader>fr", mode = {"o"}, function() require("flash").remote() end, desc = "remote-flash" },
      { "<leader>fR", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "treesitter-search" },
      { "<leader>fts", mode = { "c" }, function() require("flash").toggle() end, desc = "toggle-flash-search" },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {},
  },
  {
    "nvim-mini/mini.pairs",
    version = false,
    opts = {},
  },
})
