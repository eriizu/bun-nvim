-- INFO: run to init: nvim --headless -u /usr/local/share/nvim/site/init.site.lua "+Lazy! sync" +qa
-- /usr/local/share/nvim/site/init.site.lua
local lazypath = "/usr/local/share/nvim/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  -- Admin run only: bootstrap once (or pre-clone as admin)
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup(require("site.plugins"), {
  root = "/usr/local/share/nvim/lazy",
  lockfile = "/usr/local/share/nvim/lazy-lock.json",
  install = { missing = true },   -- admin run installs everything
  checker = { enabled = false },
  change_detection = { enabled = false },
  local_spec = false,
})
