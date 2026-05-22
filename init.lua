local cmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

local undodir = vim.fn.stdpath('data') .. '/undodir'
if vim.fn.isdirectory(undodir) == 0 then
  vim.fn.mkdir(undodir, 'p')
end

local nul = ""
if vim.fn.has('win32') then
  nul = "NUL"
else
  nul = "/dev/null"
end



local o = vim.opt

o.number = true
o.relativenumber = true
o.numberwidth = 4
o.wrap = false
o.scrolloff = 20
o.sidescrolloff = 8

o.tabstop = 2
o.shiftwidth = 2
o.shiftround = true
o.autoindent = true
o.smartindent = true
o.expandtab = true

o.ignorecase = true
o.smartcase = true
o.incsearch = true

o.cursorline = true
o.guicursor = "i:block"
o.listchars = "tab:> "
o.termguicolors = true
o.signcolumn = "yes" 
o.showmatch = true
o.matchtime = 1 
o.showmode = false
o.pumheight = 10
o.pumwidth = 20
o.pumblend = 0
o.winblend = 0


o.list = true
o.inccommand = "nosplit"

o.backup = false
o.writebackup = false
o.swapfile = false
o.undodir = undodir
o.undofile = true
o.updatetime = 300
o.timeoutlen = 500
o.ttimeoutlen = 0
o.autoread = true
o.autowrite = false

o.autochdir = false
o.iskeyword:append("_")
o.path:append("**")
o.encoding = "UTF-8"
o.fileformat = "unix"

o.completeopt = { "menuone", "popup", "noinsert", "noselect" }
o.wildmenu = true
o.wildmode = { "longest:full", "full" }
o.wildignore:append({ "*.o", "*.obj", "*.exe" })  -- Add here ignores

o.laststatus = 2

o.showtabline = 1
o.tabline = ''

-- Performance improvements
o.redrawtime = 10000
o.maxmempattern = 20000
o.lazyredraw = true
o.synmaxcol=128

vim.cmd.filetype("plugin indent on")


-- keymaps
local map = vim.keymap.set
vim.g.mapleader = " "

map("n", "<leader>gs", "<cmd>! git status<CR>")

map("n", "<leader>|",  "<cmd>vsplit<CR>")
map("n", "<leader>-",  "<cmd>split<CR>")
map("n", "<leader>w",  "<cmd>set wrap!<CR>")

map({ "n", "v" }, "Y", "y$", { desc = "Yank to EOL" })
map({ "n", "v" }, "<leader>y", "\"+y"  , { desc = "Yank to system clipboard" })
map({ "n", "v" }, "<leader>yy", "\"+yy", { desc = "Yank to system clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })

map("n", "<C-Left>", "<C-w>h")
map("n", "<C-Right>", "<C-w>l")
map("n", "<C-Up>", "<C-w>k")
map("n", "<C-Down>", "<C-w>j")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-l>", "<C-w>l")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-j>", "<C-w>j")

map("n", "<A-j>", "<cmd>m .+1<CR>==")
map("n", "<A-Down>", "<cmd>m .+1<CR>==")
map("n", "<A-k>", "<cmd>m .-2<CR>==")
map("n", "<A-Up>", "<cmd>m .-2<CR>==")
map("v", "<A-j>", "<cmd>m '>+1<CR>gv=gv")
map("v", "<A-Down>", "<cmd>m '>+1<CR>gv=gv")
map("v", "<A-k>", "<cmd>m '<-2<CR>gv=gv")
map("v", "<A-Up>", "<cmd>m '<-2<CR>gv=gv")

map("v", "<", "<gv")
map("v", ">", ">gv")

map("n", "<leader>rc", ":e " .. vim.fn.stdpath('config') .. "/init.lua<CR>", { desc = "Edit configuration" })

map("i", "<C-Space>", "<C-x><C-o>");

local attach_opts = { silent = true }
local lsp = vim.lsp
map('n', '<leader>cD', lsp.buf.declaration, attach_opts)
map('n', '<leader>cd', lsp.buf.definition, attach_opts)
map('n', '<leader>ci', lsp.buf.implementation, attach_opts)
map('n', '<leader>ch', lsp.buf.signature_help, attach_opts)
map("n", "<leader>cf", lsp.buf.format, attach_opts)
map("n", "<leader>cd", "<C-w>d", { desc = "Code diagnostic floating window" })

map("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return vim.api.nvim_replace_termcodes("<C-y>", true, false, true)
  else
    return vim.api.nvim_replace_termcodes("<Tab>", true, false, true)
  end
end, { expr = true, noremap = true, desc = "Accept active suggestion with <Tab>" })

-- ====================
-- USER MODULES
-- ====================

local execenv = require("execenv")
map("n", "<leader>h", "", { desc = "Execution environment" })
map("n", "<leader>hm", execenv.msvc, { desc = "MSVC (cmd.exe) execution environment" })
map("n", "<leader>hp", execenv.pwsh, { desc = "Powershell 7 execution environment" })
map("n", "<leader>hc", execenv.cmd, { desc = "Command Prompt execution environment" })
map("n", "<leader>hl", execenv.wsl, { desc = "Linux (WSL) execution environment" })

-- ==================== 
-- PLUGINS 
-- ==================== 

vim.pack.add({
  { src = "https://github.com/blazkowolf/gruber-darker.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
})

vim.lsp.enable({ "lua_ls", "clangd", "rust-analyzer" })
vim.diagnostic.config({
  virtual_lines = {
    current_line = true
  },
  update_in_insert = true,
})


cmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end
})

require("gruber-darker").setup({
  bold = false,
  italic = {
    strings = false,
    comments = false,
  },
})

vim.cmd.colorscheme("gruber-darker")

-- ====================
-- USEFUL FUNCTIONALITIES
-- ====================

cmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.hl.on_yank()
  end,
})

cmd("WinResized", {
  callback = function()
    -- if inside command-line window (q:), skip
    if vim.fn.getcmdwintype() ~= "" then
      return
    end

    -- otherwise, safely balance all tabs after resize
    vim.schedule(function()
      vim.cmd("tabdo wincmd =")
    end)
  end,
})

cmd("BufWritePre", {
  group = augroup,
  callback = function()
    local dir = vim.fn.expand("<afile>:p:h")
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, 'p')
    end
  end,
})

-- ==================== 
-- STATUSLINE
-- ==================== 

local cached_branch = ""
local cached_diff = ""

local function update_branch()
  vim.system({"git", "branch", "--show-current"}, { text = true }, function(obj)
    if obj.code == 0 and obj.stdout ~= "" then
      cached_branch = vim.trim(obj.stdout)
    else
      cached_branch = ""
    end
  end)
end

local function update_diff()
  local buf_name = vim.api.nvim_buf_get_name(0)
  if buf_name == "" then
    cached_diff = ""
    return
  end

  vim.system({"git", "diff", "--numstat", buf_name}, { text = true }, function(obj)
    if obj.code == 0 and obj.stdout ~= "" then
      local res = vim.trim(obj.stdout)
      local add, del = res:match("(%d+)%s+(%d+)")
      vim.schedule(function()
        cached_diff = " " .. (add or 0) .. "+ " .. (del or 0) .. "-"
        vim.cmd('redrawstatus')
      end)
    else
      vim.schedule(function()
        cached_diff = ""
      end)
    end
  end)
end

cmd({ "BufEnter", "DirChanged" }, {
  callback = function() update_branch(); update_diff() end,
})

cmd({ "BufWritePost" }, {
  callback = update_diff,
})

local function file_type()
  local ft = vim.bo.filetype

  if ft == "" then
    return "  "
  end

  return ("[" .. ft:upper() .. "]")
end

local function word_count()
  local ft = vim.bo.filetype
  if ft == "markdown" or ft == "text" or ft == "tex" then
    local words = vim.fn.wordcount().words
    return "  " .. words .. "w "
  end
  return ""
end

local function file_size()
  local size = vim.fn.getfsize(vim.fn.expand('%'))
  if size < 0 then return "" end
  if size < 1024 then
    return size .. "B "
  elseif size < 1024 * 1024 then
    return string.format("%.1fK", size / 1024)
  else
    return string.format("%.1fM", size / 1024 / 1024)
  end
end

local function mode_icon()
  local mode = vim.fn.mode()
  local modes = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",  -- Ctrl-V
    c = "COMMAND",
    s = "SELECT",
    S = "S-LINE",
    ["\19"] = "S-BLOCK",  -- Ctrl-S
    R = "REPLACE",
    r = "REPLACE",
    ["!"] = "SHELL",
    t = "TERMINAL"
  }
  return modes[mode] or "  " .. mode:upper()
end

local function lsp_status()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then return "" end
  return "  [" .. table.concat(vim.tbl_map(function(c) return c.name end, clients), ", ") .. "]"
end

local function diags_status()
  local diags = vim.diagnostic;
  local count = {
    errors = #diags.get(0, { severity = diags.severity.ERROR }),
    warnings = #diags.get(0, { severity = diags.severity.WARN }),
    info = #diags.get(0, { severity = diags.severity.INFO }),
    hints = #diags.get(0, { severity = diags.severity.HINT }),
  }

  local parts = {}
  table.insert(parts, "%#DiagnosticError#" .. count.errors   .. "%*")
  table.insert(parts, "%#DiagnosticWarn#" .. count.warnings .. "%*")
  table.insert(parts, "%#DiagnosticInfo#" .. count.info .. "%*")
  table.insert(parts, "%#DiagnosticHint#" .. count.hints .. "%*")

  return (count.errors + count.warnings + count.hints + count.info) > 0 and ("  [" .. table.concat(parts, " ") .. "]") or ""
end

_G.git_branch = function()
  return cached_branch ~= "" and ("git:" .. cached_branch .. cached_diff) or ""
end
_G.mode_icon = mode_icon
_G.file_type = file_type
_G.file_size = file_size
_G.lsp_status = lsp_status
_G.word_count = word_count
_G.diags_status = diags_status

_G.render_statusline = function()
  return table.concat {
    "  ",
    mode_icon(),
    "  │ %f %h%m%r ",
    git_branch(),
    " │ ",
    file_type(),
    lsp_status(),
    diags_status(),
    " | ",
    file_size(),
    word_count(),
    "%=",
    "%l:%c  %P ",
    " |  ",
    os.date("%R"),
    "  ",
  }
end

vim.opt.statusline = "%!v:lua.render_statusline()"
