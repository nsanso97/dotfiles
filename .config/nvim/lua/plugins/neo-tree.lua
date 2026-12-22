return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      { "<leader>e", ":Neotree reveal<CR>", desc = "Focus Explorer" },
      { "<leader>E", ":Neotree close<CR>", desc = "Close Explorer" },
    },
    init = function() end, -- drop LazyVim's open-on-directory autocmd
    opts = {
      window = { position = "right" },
      filesystem = {
        hijack_netrw_behavior = "disabled",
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
