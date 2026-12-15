local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		'git',
		'clone',
		'--filter=blob:none',
		'https://github.com/folke/lazy.nvim.git',
		'--branch=stable',
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
	{ import = 'karhdo.plugins' },
	{ import = 'karhdo.plugins.lsp' },
}, {
	-- No plugin needs luarocks; without this :checkhealth lazy reports missing hererocks.
	rocks = { enabled = false },
})
