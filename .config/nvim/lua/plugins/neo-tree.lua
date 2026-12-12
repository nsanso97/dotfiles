return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      { "<leader>e", ":Neotree reveal<CR>", desc = "Focus Explorer" },
      { "<leader>E", ":Neotree close<CR>", desc = "Close Explorer" },
    },
    opts = {
      window = { position = "right" },
      filesystem = {
        follow_current_file = { enabled = false },
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
          never_show = { ".git" },
        },
      },
    },
  },
}
