-- Resolve tool binaries: project-local first (node_modules/.bin and .venv/bin up to the git root,
-- <root>/bin from e.g. foresight's `make tools`, <root>/*/.venv/bin), then PATH.
-- Mason is appended to PATH (plugins/tooling.lua), so system installs beat it.
local M = {}

---@param name string
---@param path? string file or dir to search from (default: current buffer, then cwd)
function M.tool(name, path)
  if not path or path == "" then
    path = vim.api.nvim_buf_get_name(0)
  end
  if path == "" then
    path = vim.uv.cwd()
  end
  local root = vim.fs.root(path, ".git") or vim.uv.cwd()
  local candidates = {}
  local dir = vim.fn.isdirectory(path) == 1 and path or vim.fs.dirname(path)
  local d = dir
  while d do
    vim.list_extend(candidates, { d .. "/node_modules/.bin/" .. name, d .. "/.venv/bin/" .. name })
    local parent = vim.fs.dirname(d)
    d = (d ~= root and parent ~= d) and parent or nil
  end
  table.insert(candidates, root .. "/bin/" .. name)
  vim.list_extend(candidates, vim.fn.glob(root .. "/*/.venv/bin/" .. name, true, true))
  for _, c in ipairs(candidates) do
    if vim.fn.executable(c) == 1 then
      return c
    end
  end
  return name
end

-- LSP `cmd` that starts the project-pinned binary for the client's root.
---@param name string
---@param args? string[]
function M.lsp_cmd(name, args)
  return function(dispatchers, config)
    local cmd = vim.list_extend({ M.tool(name, config.root_dir) }, args or {})
    return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir, env = config.cmd_env })
  end
end

-- conform `command` resolving the project-pinned binary for the buffer.
---@param name string
function M.conform_cmd(name)
  return function(_, ctx)
    return M.tool(name, ctx.filename)
  end
end

-- nvim-lint `cmd` resolving the project-pinned binary for the current buffer.
---@param name string
function M.lint_cmd(name)
  return function()
    return M.tool(name)
  end
end

---@param names string[]
---@param path? string
function M.find_up(names, path)
  path = path or vim.api.nvim_buf_get_name(0)
  return vim.fs.find(names, { upward = true, path = vim.fs.dirname(path) })[1]
end

return M
