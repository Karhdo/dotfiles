-- Completion menu with LSP, snippet, buffer and path sources.

local function accept_copilot()
	if vim.g.loaded_copilot and vim.fn['copilot#GetDisplayedSuggestion']().text ~= '' then
		return vim.fn['copilot#Accept']('')
	end
end

return {
	'saghen/blink.cmp',
	version = '1.*',
	event = 'InsertEnter',
	dependencies = {
		'rafamadriz/friendly-snippets',
		'nvim-mini/mini.icons',
	},
	opts = {
		keymap = {
			preset = 'none',
			['<C-p>'] = { 'select_prev', 'fallback' },
			['<C-n>'] = { 'select_next', 'fallback' },
			-- Nothing is preselected, so an open menu does not swallow Tab from Copilot.
			['<Tab>'] = { 'accept', 'snippet_forward', accept_copilot, 'fallback' },
			['<S-Tab>'] = { 'snippet_backward', 'fallback' },
			['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
			['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
			['<C-Space>'] = { 'show', 'fallback' },
			['<C-e>'] = { 'cancel', 'fallback' },
		},
		sources = {
			default = { 'lsp', 'snippets', 'buffer', 'path' },
		},
		cmdline = { enabled = false },
		completion = {
			list = { selection = { preselect = false, auto_insert = true } },
			documentation = {
				auto_show = true,
				window = { border = require('karhdo.core.styles').border },
			},
			menu = {
				draw = {
					columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' }, { 'source_name' } },
					components = {
						kind_icon = {
							text = function(ctx)
								return require('mini.icons').get('lsp', ctx.kind) .. ' '
							end,
							highlight = function(ctx)
								return select(2, require('mini.icons').get('lsp', ctx.kind))
							end,
						},
					},
				},
			},
		},
	},
}
