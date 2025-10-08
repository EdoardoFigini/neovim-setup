local cmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

local undodir = ""
if vim.fn.has('win32') then
  undodir = os.getenv('LOCALAPPDATA') .. '/.nvim-data/undodir'
else
  undodir = os.getenv('HOME') .. '/.nvim-data/undodir'
end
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
o.listchars = "tab: ,multispace:|   "
o.termguicolors = true
o.signcolumn = "yes" 
o.showmatch = true
o.matchtime = 1 
o.showmode = false
o.pumheight = 30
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
o.clipboard:append("unnamedplus")
o.encoding = "UTF-8"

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

map("n", "Y", "y$", { desc = "Yank to EOL" })

map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })

map("n", "<leader>cf", vim.lsp.buf.format)
map("n", "<leader>cd", "<C-w>d", { desc = "Code diagnostic floating window" })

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

map("n", "<leader>rc", ":e " .. os.getenv("LOCALAPPDATA") .. "/nvim/init.lua<CR>", { desc = "Edit configuration" })

-- ==================== 
-- PLUGINS 
-- ==================== 

vim.pack.add({
  { src = "https://github.com/blazkowolf/gruber-darker.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
})

vim.lsp.enable({ "lua_ls", "clangd" })
vim.diagnostic.config({
  virtual_lines = {
    current_line = true
  }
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


-- useful functionalities

cmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.highlight.on_yank()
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

local function update_branch()
  vim.system({"git", "branch", "--show-current"}, { text = true }, function(obj)
    if obj.code == 0 and obj.stdout ~= "" then
      cached_branch = "  " .. vim.trim(obj.stdout) .. " "
    else
      cached_branch = ""
    end
  end)
end

vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged" }, {
  callback = update_branch,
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
    return "  " .. words .. " words "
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

_G.git_branch = function()
  return cached_branch
end
_G.mode_icon = mode_icon
_G.file_type = file_type
_G.file_size = file_size
_G.lsp_status = lsp_status

function update_statusline()
  vim.api.nvim_set_option_value(
    "statusline",
    table.concat {
      "  ",
      "%{v:lua.mode_icon()}",
      "  │ %t %h%m%r",
      "%{v:lua.git_branch()}",
      " │ ",
      "%{v:lua.file_type()}",
      "%{v:lua.lsp_status()}",
      " | ",
      "%{v:lua.file_size()}",
      "%=",                     -- Right-align everything after this
      "%l:%c  %P ",             -- Line:Column and Percentage
      " |  ",
      "%{strftime('%R')}",
      "  ",
    },
    { scope = "local" }
  )
end

cmd({"WinEnter", "BufEnter"}, {
  callback = update_statusline
})

update_statusline()
