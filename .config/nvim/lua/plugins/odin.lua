-- Odin + GLSL (moonlight)
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "odin", "glsl" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ols = {
          mason = false,
          cmd = { "ols" },
          -- formatting via conform/odinfmt only; project ols.json is merged on top
          init_options = { checker_args = "-vet -strict-style", enable_format = false },
        },
        -- system package (/usr/bin), handles #include in .vert/.frag/.comp
        glsl_analyzer = { mason = false },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { odin = { "odinfmt" } },
      -- only where the project opts in (moonlight has no odinfmt.json and isn't odinfmt-clean)
      formatters = {
        odinfmt = {
          condition = function(_, ctx)
            return vim.fs.find("odinfmt.json", { upward = true, path = ctx.dirname })[1] ~= nil
          end,
        },
      },
    },
  },
}
