-- Installs LSP servers and tools, and enables the installed servers.
return {
	'mason-org/mason-lspconfig.nvim',
	-- Must run before the first FileType so its servers get enabled.
	event = { 'BufReadPre', 'BufNewFile' },
	dependencies = {
		{
			'mason-org/mason.nvim',
			cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUpdate', 'MasonLog' },
			opts = {
				ui = {
					icons = {
						package_pending = '➜',
						package_installed = '',
						package_not_installed = '',
					},
				},
			},
		},
		{
			'WhoIsSethDaniel/mason-tool-installer.nvim',
			opts = {
				-- Keep in sync with formatting.lua and linting.lua.
				ensure_installed = {
					'stylua',
					'prettierd',
					'codespell',
					'google-java-format',
					'ktlint',
					'goimports',
					-- Used by bashls for diagnostics.
					'shellcheck',
					-- JetBrains builds are EAP and stop starting (exit code 7) after a few months.
					-- Pinned while the Mason registry still lists the expired v263.7084.0
					-- (auto_update would downgrade to it); back to auto_update once it moves on.
					{ 'kotlin-lsp', version = 'kotlin-lsp/v271.2085.0' },
				},
				debounce_hours = 24,
			},
			config = function(_, opts)
				local installer = require('mason-tool-installer')
				installer.setup(opts)
				-- Its startup check hangs off VimEnter, which has passed when nvim started without a file.
				if vim.v.vim_did_enter == 1 then
					installer.run_on_start()
				end
			end,
		},
		'neovim/nvim-lspconfig',
	},
	opts = {
		ensure_installed = {
			'ts_ls',
			'html',
			'cssls',
			'tailwindcss',
			'lua_ls',
			'prismals',
			'pyright',
			'ruff',
			'eslint',
			'jdtls',
			'terraformls',
			'yamlls',
			'jsonls',
			'taplo',
			'bashls',
			'dockerls',
			'postgres_lsp',
			'texlab',
			'marksman',
			'gopls',
		},
		-- jdtls is started by nvim-jdtls (jdtls.lua).
		automatic_enable = {
			exclude = { 'jdtls' },
		},
	},
}
