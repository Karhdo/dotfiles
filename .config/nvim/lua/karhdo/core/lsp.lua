-- LSP keymaps on attach and diagnostic display; per-server config is in plugins/lsp/.
local styles = require('karhdo.core.styles')
local icons = styles.icons.diagnostics

-- Floats are transparent, so they need a border to stand out from the code.
local float_border = 'rounded'
local hover_opts = { border = float_border, max_width = 100, max_height = 25 }

vim.api.nvim_create_autocmd('LspAttach', {
	group = vim.api.nvim_create_augroup('KarhdoLspAttach', { clear = true }),
	callback = function(ev)
		local function map(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
		end

		map('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
		map('n', 'gD', vim.lsp.buf.declaration, 'Go to declaration')
		map('n', 'gi', '<Cmd>FzfLua lsp_implementations<CR>', 'Show LSP implementations')
		map('n', 'gR', '<Cmd>FzfLua lsp_references<CR>', 'Show LSP references')
		map('n', 'K', function()
			vim.lsp.buf.hover(hover_opts)
		end, 'Show documentation under cursor')
		map('n', '<leader>rn', vim.lsp.buf.rename, 'Rename symbol')
		map('n', '<leader>ca', vim.lsp.buf.code_action, 'Code action')
		map('n', '<leader>lr', '<Cmd>LspRestart<CR>', 'Restart LSP server')

		map('n', '<leader>D', '<Cmd>FzfLua diagnostics_document<CR>', 'Show buffer diagnostics')
		map('n', '[d', function()
			vim.diagnostic.jump({ count = -1, float = true })
		end, 'Previous diagnostic')
		map('n', ']d', function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, 'Next diagnostic')

		-- Not gated on supports_method: jdtls registers inlay hints after LspAttach.
		map('n', '<leader>ih', function()
			local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
			vim.lsp.inlay_hint.enable(not enabled, { bufnr = ev.buf })
		end, 'Toggle inlay hints')
	end,
})

-- On by default since 0.12: cssls and tailwindcss would paint color swatches.
vim.lsp.document_color.enable(false)

local severity = vim.diagnostic.severity

-- Show only the most severe diagnostic per line, across every server and linter.
local virtual_text = vim.diagnostic.handlers.virtual_text
local most_severe_ns = vim.api.nvim_create_namespace('KarhdoMostSevere')
vim.diagnostic.handlers.virtual_text = {
	show = function(_, bufnr, _, opts)
		local by_line = {}
		for _, diagnostic in ipairs(vim.diagnostic.get(bufnr)) do
			local current = by_line[diagnostic.lnum]
			if not current or diagnostic.severity < current.severity then
				by_line[diagnostic.lnum] = diagnostic
			end
		end
		virtual_text.show(most_severe_ns, bufnr, vim.tbl_values(by_line), opts)
	end,
	hide = function(_, bufnr)
		virtual_text.hide(most_severe_ns, bufnr)
	end,
}

vim.diagnostic.config({
	signs = {
		text = {
			[severity.ERROR] = icons.error,
			[severity.WARN] = icons.warn,
			[severity.INFO] = icons.info,
			[severity.HINT] = icons.hint,
		},
		-- Hints are left out: they mostly mark unused code, which is already dimmed.
		linehl = {
			[severity.ERROR] = 'DiagnosticLineError',
			[severity.WARN] = 'DiagnosticLineWarn',
			[severity.INFO] = 'DiagnosticLineInfo',
		},
	},
	virtual_text = {
		spacing = 4,
		source = 'if_many', -- Name the server only when several report on the buffer
		prefix = function(diagnostic)
			return icons[({ 'error', 'warn', 'info', 'hint' })[diagnostic.severity]]
		end,
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { scope = 'cursor', focusable = false, border = float_border },
})
