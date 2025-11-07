source /usr/share/nvim/archlinux.lua

" Global Neovim config (applies when user has no ~/.config/nvim/init.*)

" Run Lua for the real setup (lazy, settings, etc.)
lua << EOF
-- Shared lazy.nvim path (preinstalled by admin)
local lazypath = "/usr/local/share/nvim/lazy/lazy.nvim"
local uv = (vim.uv or vim.loop)

-- Admin should have already cloned lazy.nvim and plugins to shared root.
-- For users (read-only), we just prepend to rtp.
if uv.fs_stat(lazypath) then
  vim.opt.rtp:prepend(lazypath)
end

vim.opt.rtp:prepend("/usr/local/share/nvim/site")
-- Global options (examples)
vim.opt.number = true
vim.opt.scrolloff = 5
vim.opt.title = true
vim.opt.breakindent = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.cursorcolumn = true
vim.opt.backspace = "indent,eol,start"
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.cmd([[:set showtabline=1]])
vim.opt.listchars = "tab:→ ,nbsp:+,trail:·,extends:→,precedes:←"
vim.opt.wildignore:append(
	".git,.hg,.svn,*.pyc,*.o,*.jpg,*.jpeg,*.png,*.gif,*.zip,*.DS_Store,*/node_modules/*,*/bower_modules/*"
)
vim.g.mapleader = " "
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = { "*" },
	command = [[%s/\s\+$//e]],
})
vim.opt.colorcolumn = "80"
vim.keymap.set("t", "<C-W>", "<C-\\><C-n>")
vim.keymap.set("n", "<leader>tc", ":tabnew<cr>", { desc = "tab create", silent = true })
vim.keymap.set("n", "<leader>tk", ":tabnext<cr>", { desc = "tab next", silent = true })
vim.keymap.set("n", "<leader>tk", ":tabprevious<cr>", { desc = "tab previous", silent = true })
vim.keymap.set("n", "<leader>tx", ":tabclose<cr>", { desc = "tab close", silent = true })

vim.keymap.set("n", "<M-right>", ":tabnext<cr>", { desc = "tab next", silent = true })
vim.keymap.set("n", "<M-left>", ":tabprevious<cr>", { desc = "tab previous", silent = true })
vim.keymap.set("n", "<M-k>", ":tabnext<cr>", { desc = "tab next", silent = true })
vim.keymap.set("n", "<M-j>", ":tabprevious<cr>", { desc = "tab previous", silent = true })

vim.opt_local.autoindent = true
vim.opt_local.smartindent = true
vim.opt_local.shiftwidth = 4
vim.opt_local.softtabstop = 4
vim.opt_local.tabstop = 4
vim.opt_local.expandtab = true
vim.opt_local.smarttab = true

vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.tabstop = 4
vim.opt.expandtab = true
vim.opt.smarttab = true

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "c" },
  callback = function(ev)
    vim.bo[ev.buf].cindent      = true
    vim.bo[ev.buf].cinoptions   = "(0"
    vim.bo[ev.buf].comments      = "s1:/*,mb: * ,ex: */"
    vim.bo[ev.buf].commentstring   = "// %s"
  end,
})

local function get_username()
  local uname = os.getenv("USER")
  if uname and #uname > 0 then
    return uname
  end
  local ok, out = pcall(vim.fn.systemlist, "id -un")
  if ok and out and #out > 0 and out[1] ~= "" then
    return out[1]
  end
  return "unknown"
end

local function format_with_commentstring(lines, buf)
  buf = buf or 0
  local cs = vim.api.nvim_get_option_value("commentstring", { buf = buf })
  if not cs or cs == "" then
    cs = "/* %s */"
  end
  if not cs:find("%%s") then
    if cs:match("%S$") then
      cs = cs .. " %s"
    else
      cs = cs .. "%s"
    end
  end
  local out = {}
  for _, l in ipairs(lines) do
    local safe = l:gsub("%%", "%%%%")
    table.insert(out, string.format(cs, safe))
  end
  return out
end

local function parse_block_comment_parts(buf)
  buf = buf or 0
  local comments =
    vim.api.nvim_get_option_value("comments", { buf = buf }) or ""
  local start_leader, middle_leader, end_leader

  for part in comments:gmatch("[^,]+") do
    local flags, leader = part:match("^([^:]+):(.*)$")
    if flags and leader then
      if not start_leader and flags:find("s") then
        start_leader = leader
      end
      if not middle_leader and flags:find("m") then
        middle_leader = leader
      end
      if not end_leader and flags:find("e") then
        end_leader = leader
      end
    end
  end

  return start_leader, middle_leader, end_leader
end

local function ensure_space_after(leader)
  if not leader or leader == "" then
    return ""
  end
  if leader:match("%s$") then
    return leader
  end
  return leader .. " "
end

local function create_header()
  local project = vim.fn.input("Project name: ")
  if project == nil or project == "" then
    project = "PROJECT_NAME"
  end

  local description = vim.fn.input("Description: ")
  if description == nil or description == "" then
    description = "DESCRIPTION"
  end

  local created_on = os.date("%Y-%m-%d - %H:%M %z")
  local author = get_username()

  local core = {
    "Bunny Pedagogical & Technical Lab",
    "project: " .. project,
    "created on:  " .. created_on,
    "1st author:  " .. author,
    "description: " .. description,
  }

  -- Try to build a true block using 'comments' s/m/e parts
  local s, m, e = parse_block_comment_parts(0)

  local header_lines = {}
  if s and e then
    -- Block comment available
    table.insert(header_lines, s)

    if m and m ~= "" then
      local mid = ensure_space_after(m)
      for _, l in ipairs(core) do
        table.insert(header_lines, mid .. l)
      end
    else
      -- No middle leader (e.g., Lua --[[ ... ]]): just put lines inside
      for _, l in ipairs(core) do
        table.insert(header_lines, l)
      end
    end

    table.insert(header_lines, e)
  else
    -- Fallback: line comments via 'commentstring', wrapped with an empty
    -- commented line above/below for a "block-ish" look
    local commented = format_with_commentstring(core, 0)
    local border = format_with_commentstring({ "" }, 0)[1]
    -- header_lines = { border }
    vim.list_extend(header_lines, commented)
    -- table.insert(header_lines, border)
  end

  table.insert(header_lines, "")
  vim.api.nvim_buf_set_lines(0, 0, 0, false, header_lines)
end

-- Mapping: <leader>ch to create the header
vim.keymap.set("n", "<leader>ch", create_header, { desc = "Create header" })

-- Load the site-wide plugin spec via lazy.nvim
-- Spec module lives under the system site Lua path (see step 3)
require("lazy").setup({ import = "site.plugins" }, {
  root = "/usr/local/share/nvim/lazy",          -- shared, read-only for users
  lockfile = "/usr/local/share/nvim/lazy-lock.json",
  install = { missing = false },                -- don't try to clone in user sessions
  checker = { enabled = false },
  change_detection = { enabled = false },
  local_spec = false,                           -- ignore project .lazy.lua
  readme = { enabled = false },
})
EOF
