-- VSCode-style diff review: changes, history, PRs and merge conflicts.
return {
	'esmuellert/codediff.nvim',
	cmd = 'CodeDiff',
	keys = {
		{ '<leader>gd', '<Cmd>CodeDiff<CR>', desc = 'Review git changes' },
		{ '<leader>gh', '<Cmd>CodeDiff history<CR>', desc = 'Repo commit history' },
		{ '<leader>gf', '<Cmd>CodeDiff history %<CR>', desc = 'Current file history' },
	},
	opts = {
		diff = {
			layout = 'side-by-side',
			compute_moves = true,
		},
		explorer = {
			view_mode = 'tree',
			line_stats = { enabled = true },
		},
		-- Same hunk keys as gitsigns.
		keymaps = {
			view = {
				next_hunk = { ']h', ']c' },
				prev_hunk = { '[h', '[c' },
				toggle_stage = { '-', '<leader>hS' },
			},
		},
	},
}
