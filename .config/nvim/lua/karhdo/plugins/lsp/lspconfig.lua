-- Per-server LSP config; Mason (mason.lua) installs and enables the servers.

-- ts_ls ships every inlay hint category switched off.
local ts_inlay_hints = {
	includeInlayParameterNameHints = 'all',
	includeInlayParameterNameHintsWhenArgumentMatchesName = false,
	includeInlayFunctionParameterTypeHints = true,
	includeInlayVariableTypeHints = true,
	includeInlayVariableTypeHintsWhenTypeMatchesName = false,
	includeInlayPropertyDeclarationTypeHints = true,
	includeInlayFunctionLikeReturnTypeHints = true,
	includeInlayEnumMemberValueHints = true,
}

-- Pyright only sees the python on PATH: use the nearest .venv (one per service in monorepos).
local function use_project_venv(_, config)
	local venv = vim.fs.find('.venv', { path = config.root_dir, upward = true, type = 'directory' })[1]
		or vim.env.VIRTUAL_ENV
	local python = venv and venv .. '/bin/python'
	if python and vim.uv.fs_stat(python) then
		config.settings.python = vim.tbl_extend('force', config.settings.python or {}, { pythonPath = python })
	end
end

-- The stock root_dir falls back to .git and starts in every repo.
local function tailwind_root_dir(bufnr, on_dir)
	local fname = vim.api.nvim_buf_get_name(bufnr)
	local markers = require('lspconfig.util').insert_package_json({
		'tailwind.config.js',
		'tailwind.config.cjs',
		'tailwind.config.mjs',
		'tailwind.config.ts',
		'postcss.config.js',
		'postcss.config.cjs',
		'postcss.config.mjs',
		'postcss.config.ts',
	}, 'tailwindcss', fname)
	local found = vim.fs.find(markers, { path = fname, upward = true })[1]
	if found then
		on_dir(vim.fs.dirname(found))
	end
end

-- kotlin_lsp's Gradle daemon outlives nvim and keeps burning CPU, so tag it with
-- this nvim's pid and kill it on quit.
local kotlin_owner = tostring(vim.fn.getpid())

local function kill_kotlin_processes()
	local tag = 'NVIM_KOTLIN_LSP_OWNER=' .. kotlin_owner .. '%f[^%d]'
	for _, line in ipairs(vim.fn.systemlist({ 'ps', '-AEww', '-o', 'pid=,command=' })) do
		if line:find(tag) then
			vim.uv.kill(tonumber(line:match('^%s*(%d+)')), 'sigterm')
		end
	end
end

local servers = {
	ts_ls = {
		settings = {
			typescript = { inlayHints = ts_inlay_hints },
			javascript = { inlayHints = ts_inlay_hints },
		},
	},
	pyright = {
		settings = {
			pyright = {
				-- ruff sorts imports.
				disableOrganizeImports = true,
				disableTaggedHints = true,
			},
		},
		before_init = use_project_venv,
	},
	ruff = {
		on_attach = function(client)
			client.server_capabilities.hoverProvider = false
		end,
	},
	-- jsonls validates nothing unless validate.enable is sent.
	jsonls = {
		settings = {
			json = {
				validate = { enable = true },
				schemas = {
					{ fileMatch = { '*.avsc' }, url = 'https://www.schemastore.org/avro-avsc.json' },
				},
			},
		},
	},
	gopls = {
		settings = {
			gopls = {
				staticcheck = true,
				-- gopls ships every inlay hint category switched off.
				hints = {
					assignVariableTypes = true,
					compositeLiteralFields = true,
					constantValues = true,
					functionTypeParameters = true,
					parameterNames = true,
					rangeVariableTypes = true,
				},
			},
		},
	},
	tailwindcss = { root_dir = tailwind_root_dir },
	-- Fall back to the git root so plain .sql files get checked too.
	postgres_lsp = {
		root_markers = { 'postgres-language-server.jsonc', '.git' },
		workspace_required = false,
	},
	kotlin_lsp = {
		cmd_env = { NVIM_KOTLIN_LSP_OWNER = kotlin_owner },
		-- A server busy indexing ignores the polite shutdown on quit.
		exit_timeout = 1000,
	},
}

return {
	'neovim/nvim-lspconfig',
	event = { 'BufReadPre', 'BufNewFile' },
	dependencies = {
		'saghen/blink.cmp',
		'antosha417/nvim-lsp-file-operations',
	},
	config = function()
		-- willRename/didRename let servers update imports when nvim-tree moves a file.
		vim.lsp.config('*', {
			capabilities = vim.tbl_deep_extend(
				'force',
				require('blink.cmp').get_lsp_capabilities(),
				require('lsp-file-operations').default_capabilities()
			),
		})

		for name, config in pairs(servers) do
			vim.lsp.config(name, config)
		end

		vim.api.nvim_create_autocmd('VimLeavePre', {
			group = vim.api.nvim_create_augroup('KarhdoKotlinLspCleanup', { clear = true }),
			callback = kill_kotlin_processes,
		})
	end,
}
