-- Follows macOS light/dark appearance.
-- Startup uses the last applied theme (no blocking calls); the system mode is
-- checked asynchronously on VimEnter/FocusGained and the theme is switched only
-- when it differs.
-- Note: no top-level requires, chadrc requires this module while nvconfig loads.

local M = {}

local themes = { dark = "everforest", light = "everforest_light" }
local state_file = vim.fn.stdpath "state" .. "/theme_mode"

local function read_mode()
  local f = io.open(state_file, "r")
  if not f then
    return nil
  end
  local mode = f:read "*l"
  f:close()
  return mode
end

local function write_mode(mode)
  local f = io.open(state_file, "w")
  if not f then
    return
  end
  f:write(mode)
  f:close()
end

M.cached = function()
  return themes[read_mode()] or themes.light
end

local function apply(mode)
  local theme = themes[mode]
  local opts = require("nvconfig").base46
  if opts.theme == theme then
    return
  end

  opts.theme = theme
  require("base46").load_all_highlights()
  write_mode(mode)
end

M.sync = function()
  vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }, function(res)
    local mode = (res.stdout or ""):match "Dark" and "dark" or "light"
    vim.schedule(function()
      apply(mode)
    end)
  end)
end

M.setup = function()
  if vim.fn.has "mac" == 0 then
    return
  end

  vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained" }, {
    group = vim.api.nvim_create_augroup("SystemTheme", { clear = true }),
    callback = M.sync,
  })
end

return M
