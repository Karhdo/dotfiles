-- Formatters via conform.nvim; keep the tools in sync with lsp/mason.lua.

-- Mason's ktlint wrapper spawns an extra JVM and ignores JAVA_OPTS (~3.5s a run);
-- calling java directly with an AppCDS archive takes ~1.2s.
local ktlint_jar = vim.fn.expand('~/.local/share/nvim/mason/packages/ktlint/ktlint')
local ktlint_cds = vim.fn.stdpath('cache') .. '/ktlint.jsa'

local function ktlint_cds_fresh()
	local jar = vim.uv.fs_stat(ktlint_jar)
	local cds = vim.uv.fs_stat(ktlint_cds)
	return jar ~= nil and cds ~= nil and cds.mtime.sec >= jar.mtime.sec
end

-- AppCDS only archives classes that got loaded, so priming needs a real format run.
local function ktlint_build_cds()
	if not vim.uv.fs_stat(ktlint_jar) or ktlint_cds_fresh() then
		return
	end
	vim.system({
		'java',
		'-Xlog:disable',
		'-XX:ArchiveClassesAtExit=' .. ktlint_cds,
		'-Xmx512m',
		'-jar',
		ktlint_jar,
		'--format',
		'--stdin',
		'--stdin-path=' .. vim.fn.getcwd() .. '/KtlintWarmup.kt',
		'--log-level=none',
	}, { stdin = 'class KtlintWarmup {\n    fun run() = Unit\n}\n' })
end

-- JVM formatters pay ~2-3s of startup on every run.
local timeout_ms = {
	kotlin = 15000,
	java = 15000,
}

local function format()
	if vim.bo.filetype == 'kotlin' then
		ktlint_build_cds()
	end

	require('conform').format({
		lsp_format = 'fallback',
		async = false,
		timeout_ms = timeout_ms[vim.bo.filetype] or 2000,
	})
end

return {
	'stevearc/conform.nvim',
	cmd = 'ConformInfo',
	keys = {
		{ '<leader><leader>f', format, mode = { 'n', 'x' }, desc = 'Format file or selection' },
	},
	opts = {
		formatters_by_ft = {
			javascript = { 'prettierd' },
			typescript = { 'prettierd' },
			javascriptreact = { 'prettierd' },
			typescriptreact = { 'prettierd' },
			css = { 'prettierd' },
			html = { 'prettierd' },
			json = { 'prettierd' },
			yaml = { 'prettierd' },
			markdown = { 'prettierd' },
			graphql = { 'prettierd' },
			liquid = { 'prettierd' },
			lua = { 'stylua' },
			python = { 'ruff_format' },
			java = { 'google-java-format' },
			kotlin = { 'ktlint' },
			-- goimports also formats like gofmt.
			go = { 'goimports' },
		},
		formatters = {
			ktlint = {
				command = 'java',
				-- ktlint exits 1 on uncorrectable violations but still prints the formatted source.
				exit_codes = { 0, 1 },
				args = function(_, ctx)
					local args = {
						-- CDS warnings go to stdout and would end up in the buffer.
						'-Xlog:disable',
						'-Xshare:auto',
						-- No -XX:TieredStopAtLevel=1: it triples the time on large files.
						'-Xmx512m',
					}

					if ktlint_cds_fresh() then
						table.insert(args, 1, '-XX:SharedArchiveFile=' .. ktlint_cds)
					end

					vim.list_extend(args, {
						'-jar',
						ktlint_jar,
						'--format',
						'--stdin',
						-- Resolve .editorconfig from the file, not from nvim's cwd.
						'--stdin-path=' .. ctx.filename,
						'--log-level=none',
					})

					return args
				end,
			},
			prettierd = {
				env = {
					PRETTIERD_DEFAULT_CONFIG = vim.fn.expand('~/.config/prettier/prettier.config.js'),
				},
			},
		},
	},
}
