-- LSP + autocompletion
-- C#/.NET: csharp_ls (Roslyn) + csharpier (formatter)
--
-- Add a new language later:
--   1. add server name to `ensure_installed` (mason-lspconfig) -> auto install + enable
--   2. add server-specific settings to `servers` below (optional)
--   3. add formatter to `mason-tool-installer` + `conform.formatters_by_ft` (init.lua)

return {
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
  -- manage LSP servers, formatters, debuggers
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    opts = {},
  },
  -- bridge mason <-> nvim-lspconfig, auto-enable installed servers
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "csharp_ls", -- C# LSP (mason package: csharp-language-server)
      },
      automatic_enable = true,
    },
  },
  -- install non-LSP tools (formatters, debuggers...)
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "csharpier", -- C# formatter
      },
    },
  },
  -- LSP client
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp", -- for capabilities
    },
    config = function()
      vim.diagnostic.config({
        virtual_text = true,
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
      })

      -- shared capabilities for all servers (Neovim 0.11 uses "*")
      vim.lsp.config("*", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })

      -- per-server settings
      local servers = {
        csharp_ls = {
          settings = {
            csharp = {
              enable_roslyn_analyzers = true,
              enable_imports_completion = true,
              enable_references_code_lens = true,
            },
          },
        },
      }

      for name, cfg in pairs(servers) do
        vim.lsp.config(name, cfg)
      end

      -- keymaps on LSP attach (works for every language)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = args.buf, desc = desc })
          end

          map("gd", vim.lsp.buf.definition, "lsp-definition")
          map("gD", vim.lsp.buf.declaration, "lsp-declaration")
          map("gr", vim.lsp.buf.references, "lsp-references")
          map("gi", vim.lsp.buf.implementation, "lsp-implementation")
          map("K", vim.lsp.buf.hover, "lsp-hover")
          map("<leader>rn", vim.lsp.buf.rename, "lsp-rename")
          map("<leader>ca", vim.lsp.buf.code_action, "lsp-code-action")
          map("<leader>d", vim.diagnostic.open_float, "diagnostic-open-float")
          map("[d", vim.diagnostic.goto_prev, "diagnostic-prev")
          map("]d", vim.diagnostic.goto_next, "diagnostic-next")
        end,
      })
    end,
  },
  -- autocompletion
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
      })

      -- command-line completion (:/)
      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
          { name = "path" },
        }, {
          { name = "cmdline" },
        }),
      })
    end,
  },
}
