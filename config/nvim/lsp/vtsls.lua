-- vtsls instead of ts_ls on macOS: Homebrew's typescript is 7.x (the native
-- Go port), which has no tsserver for typescript-language-server to drive.
-- vtsls bundles its own TypeScript 5.x, and a project's node_modules
-- TypeScript still wins when there is one.

-- Find @vue/typescript-plugin next to wherever vue-language-server is
-- installed (Homebrew keeps it under libexec, npm under lib/node_modules),
-- by following the binary's symlink back to its package.
local function vue_plugin()
	local exe = vim.fn.exepath("vue-language-server")
	if exe == "" then
		return nil
	end
	local real = vim.uv.fs_realpath(exe)
	local pkg = real and vim.fs.root(real, "package.json")
	local dir = pkg and pkg .. "/node_modules/@vue/typescript-plugin"
	return dir and vim.uv.fs_stat(dir) and dir or nil
end

local plugin = vue_plugin()

return {
	cmd = { "vtsls", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"vue",
	},
	root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
	settings = {
		vtsls = {
			-- Lets vtsls understand the <script> part of .vue files; vue_ls.lua
			-- forwards its requests here.
			tsserver = {
				globalPlugins = plugin and {
					{
						name = "@vue/typescript-plugin",
						location = plugin,
						languages = { "vue" },
						configNamespace = "typescript",
					},
				} or {},
			},
		},
	},
}
