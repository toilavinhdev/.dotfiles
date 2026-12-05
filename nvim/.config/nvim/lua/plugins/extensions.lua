-- extensions: editing helpers & small quality-of-life plugins

return {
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
    "nvim-mini/mini.pairs",
    version = false,
    opts = {},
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
}
