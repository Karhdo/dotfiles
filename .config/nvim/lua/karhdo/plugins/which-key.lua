-- Popup listing the keys after a prefix; label every new <leader> prefix here.
return {
	'folke/which-key.nvim',
	event = 'VeryLazy',
	opts = {
		spec = {
			{ '<leader>b', group = 'buffers' },
			{ '<leader>c', group = 'code / conflicts' },
			{ '<leader>g', group = 'git review (codediff)' },
			{ '<leader>h', group = 'git hunks (gitsigns)' },
			{ '<leader>s', group = 'splits' },
			{ '<leader>y', group = 'yank paths' },
			{ ';', group = 'find (fzf-lua)' },
		},
	},
}
