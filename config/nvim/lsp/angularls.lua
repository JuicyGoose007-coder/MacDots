-- ngserver has to be told where TypeScript and Angular's language service
-- live. The project's own node_modules comes first, so it matches the
-- project's versions; the global install is the fallback.
-- The global node_modules is found from ngserver itself, so it works for
-- Homebrew's node and nvm alike: <prefix>/bin/ngserver links into
-- <prefix>/lib/node_modules/@angular/language-server.
local global = (function()
	local real = vim.uv.fs_realpath(vim.fn.exepath("ngserver"))
	local pkg = real and vim.fs.root(real, "package.json")
	return pkg and vim.fs.dirname(vim.fs.dirname(pkg)) or "/opt/homebrew/lib/node_modules"
end)()

return {
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		local ts = { root .. "/node_modules", global }
		local ng = { root .. "/node_modules", global .. "/@angular/language-server/node_modules" }
		return vim.lsp.rpc.start({
			"ngserver",
			"--stdio",
			"--tsProbeLocations",
			table.concat(ts, ","),
			"--ngProbeLocations",
			table.concat(ng, ","),
		}, dispatchers)
	end,
	filetypes = { "typescript", "html", "htmlangular" },
	-- Only Angular projects; plain TypeScript and HTML keep vtsls and html.
	root_markers = { "angular.json", "nx.json" },
	workspace_required = true,
}
