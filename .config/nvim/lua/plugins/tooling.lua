-- Python, shell, YAML, SQL, Markdown, TOML: honour project configs (.sqlfluff, .yamlfmt.yml,
-- .yamllint.yml, .rumdl.toml, taplo.toml, pyproject) and project-pinned binaries.
local tools = require("config.project_tools")

local yamlfmt_cfg = { ".yamlfmt", ".yamlfmt.yml", ".yamlfmt.yaml", "yamlfmt.yml", "yamlfmt.yaml" }
local yamllint_cfg = { ".yamllint", ".yamllint.yml", ".yamllint.yaml" }
local rumdl_cfg = { ".rumdl.toml", "rumdl.toml" }

local function sqlfluff_target(fname)
  -- with a project .sqlfluff, let it pick dialect/rules via the file path; else LazyVim's ansi default
  return tools.find_up({ ".sqlfluff" }, fname) and ("--stdin-filename=" .. fname) or "--dialect=ansi"
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "make", "gitignore" } },
  },
  {
    "mason-org/mason.nvim",
    opts = {
      -- system/PATH installs win; mason is the fallback
      PATH = "append",
      ensure_installed = { "shellcheck", "yamlfmt", "yamllint" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ruff = { cmd = tools.lsp_cmd("ruff", { "server" }) },
        -- uv keeps the venv next to pyproject.toml (pyright root), not activated in the shell
        pyright = {
          before_init = function(_, config)
            local py = config.root_dir and config.root_dir .. "/.venv/bin/python"
            if py and vim.fn.executable(py) == 1 then
              config.settings.python = vim.tbl_deep_extend("force", config.settings.python or {}, { pythonPath = py })
            end
          end,
        },
        bashls = {
          before_init = function(_, config)
            config.settings.bashIde = config.settings.bashIde or {}
            config.settings.bashIde.shellcheckPath = tools.tool("shellcheck", config.root_dir)
          end,
        },
        taplo = { cmd = tools.lsp_cmd("taplo", { "lsp", "stdio" }) },
        rumdl = {
          mason = false,
          cmd = tools.lsp_cmd("rumdl", { "server" }),
          root_markers = rumdl_cfg,
          workspace_required = true,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.yaml = { "yamllint" }
      opts.linters.yamllint = {
        cmd = tools.lint_cmd("yamllint"),
        args = {
          "--format",
          "parsable",
          "-c",
          function()
            return tools.find_up(yamllint_cfg)
          end,
          "-",
        },
        condition = function(ctx)
          return tools.find_up(yamllint_cfg, ctx.filename) ~= nil
        end,
      }
      opts.linters.sqlfluff = {
        cmd = tools.lint_cmd("sqlfluff"),
        args = {
          "lint",
          "--format=json",
          function()
            return sqlfluff_target(vim.api.nvim_buf_get_name(0))
          end,
          "-",
        },
      }
      -- rumdl LSP lints markdown in projects that configure it
      opts.linters["markdownlint-cli2"] = vim.tbl_extend("force", opts.linters["markdownlint-cli2"] or {}, {
        condition = function(ctx)
          return tools.find_up(rumdl_cfg, ctx.filename) == nil
        end,
      })
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      local f = opts.formatters

      f.shfmt = { command = tools.conform_cmd("shfmt"), prepend_args = { "-i", "2", "-ci" } }

      opts.formatters_by_ft.yaml = { "yamlfmt", "prettier", stop_after_first = true }
      f.yamlfmt = {
        command = tools.conform_cmd("yamlfmt"),
        condition = function(_, ctx)
          return tools.find_up(yamlfmt_cfg, ctx.filename) ~= nil
        end,
        prepend_args = function(_, ctx)
          return { "-conf", tools.find_up(yamlfmt_cfg, ctx.filename) }
        end,
      }

      f.sqlfluff = {
        command = tools.conform_cmd("sqlfluff"),
        args = function(_, ctx)
          return { "format", sqlfluff_target(ctx.filename), "-" }
        end,
      }

      local md = opts.formatters_by_ft.markdown
      opts.formatters_by_ft.markdown = function(buf)
        if tools.find_up(rumdl_cfg, vim.api.nvim_buf_get_name(buf)) then
          return { "rumdl" }
        end
        return md
      end
      f.rumdl = { command = tools.conform_cmd("rumdl") }
    end,
  },
}
