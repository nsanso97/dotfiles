-- Neo-tree replaces the snacks explorer (extra enabled in lazyvim.json).
-- No follow-current-file; <leader>e focuses the tree (opening it if needed).
local function focus(dir)
  return function()
    require("neo-tree.command").execute({ action = "focus", dir = dir() })
  end
end

return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      { "<leader>e", focus(LazyVim.root), desc = "Focus Explorer (Root Dir)" },
      { "<leader>E", focus(vim.uv.cwd), desc = "Focus Explorer (cwd)" },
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
