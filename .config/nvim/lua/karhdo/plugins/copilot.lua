-- GitHub Copilot inline suggestions.
return {
	'github/copilot.vim',
	event = 'InsertEnter',
	cmd = 'Copilot',
	-- Its <Tab> map depends on load order; blink-cmp.lua accepts suggestions instead.
	init = function()
		vim.g.copilot_no_tab_map = true
	end,
}
