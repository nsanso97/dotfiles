-- Go web stack (foresight): templ + htmx + Tailwind v4, golangci-lint v2.
-- Base Go/Tailwind support comes from the lang.go / lang.tailwind extras.
local tools = require("config.project_tools")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "templ", "html", "css" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        templ = { cmd = tools.lsp_cmd("templ", { "lsp" }) },
        html = { filetypes = { "html", "templ" } },
        htmx = { filetypes = { "html", "templ" } },
        tailwindcss = {
          filetypes_include = { "templ" },
          settings = { tailwindCSS = { includeLanguages = { templ = "html" } } },
        },
        -- runs from the go.mod dir (golangci-lint needs the module); config is found upward
        golangci_lint_ls = {
          root_markers = { "go.work", "go.mod" },
          before_init = function(_, config)
            config.init_options.command[1] = tools.tool("golangci-lint", config.root_dir)
          end,
        },
      },
    },
  },
  {
    -- replaced by golangci_lint_ls: nvim-lint runs golangcilint from nvim's cwd, outside the module
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.go = {}
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { templ = { "templ" } },
      formatters = { templ = { command = tools.conform_cmd("templ") } },
    },
  },
}
