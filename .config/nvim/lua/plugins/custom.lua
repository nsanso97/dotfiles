return {
  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/flash.nvim", enabled = false },
  {
    "catppuccin/nvim",
    opts = {
      transparent_background = true,
      custom_highlights = function(colors)
        return {
          -- Make floating windows transparent with a visible border
          NormalFloat = { bg = "none" },
          FloatBorder = { fg = colors.mantle, bg = "none" },

          -- Fix telescope transparency if it renders too dark
          TelescopeNormal = { bg = "none" },
          TelescopeBorder = { bg = "none" },

          -- Optional: keep neo-tree or sidebars slightly dark for contrast
          NeoTreeNormal = { bg = "none" },
          NeoTreeNormalNC = { bg = "none" },
        }
      end,
    },
  },
  {
    "folke/tokyonight.nvim",
    opts = {
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "tokyonight" },
  },
  {
    "folke/snacks.nvim",
    opts = {
      image = { enabled = true },
      zen = { toggles = { dim = false } },
      picker = {
        sources = {
          files = {
            hidden = true,
            ignored = true,
          },
        },
      },
    },
  },
  {
    "folke/noice.nvim",
    opts = { cmdline = { view = "cmdline" } },
  },
  {
    "saghen/blink.cmp",
    opts = { keymap = { preset = "super-tab" } },
  },
  {
    "nvim-mini/mini.align",
    version = false, -- Follows LazyVim's convention of using the latest main branch
    keys = {
      { "ga", mode = { "n", "x" }, desc = "Align" },
      { "gA", mode = { "n", "x" }, desc = "Align with preview" },
    },
    opts = {},
  },
  {
    "stevearc/oil.nvim",
    lazy = false, -- needed to hijack `nvim .`
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
    },
    keys = {
      { "-", ":Oil<CR>", desc = "Oil" },
    }
  },
}
