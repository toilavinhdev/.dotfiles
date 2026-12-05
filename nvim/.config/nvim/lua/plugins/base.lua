-- base plugins: layout, colors, utilities

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },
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
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        cs = { "csharpier" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
    },
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true }) end, desc = "format-buffer" },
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
}
