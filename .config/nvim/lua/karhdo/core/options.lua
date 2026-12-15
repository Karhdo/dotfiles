local opt = vim.opt

vim.g.netrw_liststyle = 3

opt.mouse = 'a'
opt.number = true
opt.relativenumber = true
opt.numberwidth = 5
opt.cursorline = true
opt.termguicolors = true
opt.background = 'dark'
opt.signcolumn = 'yes'

opt.clipboard = 'unnamedplus'

opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

opt.wrap = true
opt.linebreak = true
opt.breakindent = true

opt.list = true
opt.listchars:append('eol:↴')

opt.splitright = true
opt.splitbelow = true

opt.ignorecase = true
opt.smartcase = true

opt.timeoutlen = 500

vim.filetype.add({ extension = { avsc = 'json' } })
