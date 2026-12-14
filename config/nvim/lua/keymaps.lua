-- Write and quit
vim.keymap.set("n", "<leader>w", ":w<cr>", { silent = true, desc = "Write" })
vim.keymap.set("n", "<C-s>", ":w<cr>", { silent = true, desc = "Write" })
vim.keymap.set("n", "<leader>q", ":q<cr>", { silent = true, desc = "Quit" })
vim.keymap.set("n", "<C-q>", ":q<cr>", { silent = true, desc = "Quit" })

-- Redo
vim.keymap.set("n", "U", "<c-r>", { silent = true, desc = "Redo" })

-- Restart
vim.keymap.set("n", "<leader>R", ":restart<cr>", { silent = true, desc = "Restart" })

-- Pack update
vim.keymap.set("n", "<leader>u", function()
	vim.pack.update()
end, { silent = true, desc = "Update Packages" })

-- Browse undo history, including branches.
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>U", "<cmd>Undotree<cr>", { silent = true, desc = "Undo tree" })

vim.keymap.set("n", "<leader>xx", function()
	vim.diagnostic.setqflist()
end, { desc = "Diagnostics (quickfix)" })
vim.keymap.set("n", "<leader>xX", function()
	vim.diagnostic.setloclist()
end, { desc = "Diagnostics (location list)" })
vim.keymap.set("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })
vim.keymap.set("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })

-- vim.ui.open returns (cmd, err): the handler is only known to have
-- worked once it exits 0, so wait on it like Nvim's own gx does.
local function open_uri(uri)
	local cmd, err = vim.ui.open(uri)
	local rv = cmd and cmd:wait(1000) or nil
	if cmd and rv and rv.code ~= 0 then
		err = ("vim.ui.open: command %s (%d): %s"):format(
			rv.code == 124 and "timeout" or "failed",
			rv.code,
			vim.inspect(cmd.cmd)
		)
	end
	return err
end

-- Nvim's gx falls back to the filename under the cursor and hands it to
-- `open`, which would launch whatever app owns the file type. Local paths
-- open in this editor instead; URLs still go through `open`.
vim.keymap.set("n", "gx", function()
	for _, target in ipairs(require("vim.ui")._get_urls()) do
		if target:match("^%a[%w+.-]*:") then
			local err = open_uri(target)
			if err then
				vim.notify(err, vim.log.levels.ERROR)
			end
		elseif target ~= "" then
			local path = vim.fn.fnamemodify(target, ":p")
			if vim.uv.fs_stat(path) then
				vim.cmd.edit(vim.fn.fnameescape(path))
			else
				vim.notify("No such file: " .. target, vim.log.levels.WARN)
			end
		end
	end
end, { silent = true, desc = "Open URL, or file under cursor" })

-- If a Vite dev server (ports 5173-5199) is serving a root that contains
-- `file`, return the http URL for it so HMR/live reload works; else nil.
local function vite_url(file)
	local out = vim.system({ "lsof", "-nP", "-iTCP", "-sTCP:LISTEN", "-Fpn" }):wait()
	if out.code ~= 0 then
		return nil
	end
	local pid
	for line in out.stdout:gmatch("[^\n]+") do
		if line:sub(1, 1) == "p" then
			pid = line:sub(2)
		elseif line:sub(1, 1) == "n" then
			local port = tonumber(line:match(":(%d+)$"))
			if port and port >= 5173 and port <= 5199 then
				local cwd = vim.system({ "lsof", "-a", "-p", pid, "-d", "cwd", "-Fn" }):wait()
				local root = cwd.stdout and cwd.stdout:match("\nn([^\n]+)")
				if root and file:sub(1, #root + 1) == root .. "/" then
					return ("http://localhost:%d/%s"):format(port, file:sub(#root + 2))
				end
			end
		end
	end
end

-- Open the current file in a browser (Chrome by default): via the running
-- Vite server when there is one, otherwise straight from disk.
local browser = "Google Chrome"
vim.keymap.set("n", "<leader>ob", function()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		return vim.notify("Buffer has no file", vim.log.levels.WARN)
	end
	local target = vite_url(vim.fn.resolve(file)) or file
	vim.system({ "open", "-a", browser, target }, {}, function(out)
		if out.code ~= 0 then
			vim.schedule(function()
				vim.notify("Couldn't open in " .. browser .. ": " .. out.stderr, vim.log.levels.ERROR)
			end)
		end
	end)
end, { desc = "Open file in browser" })

-- tmux and vim-tmux-navigator share <C-h/j/k/l> for moving across
-- panes and Neovim splits.

-- Deletes feed the system clipboard now that clipboard=unnamedplus,
-- so keep an explicit way to throw text away instead.
vim.keymap.set({ "n", "v" }, "<leader>D", '"_d', { desc = "Delete to void" })

-- Visual P already leaves the registers alone (:h v_P), and unlike the
-- usual "_dP it also gets the last line right.
vim.keymap.set("x", "p", "P", { desc = "Paste without yanking" })

-- Keep the cursor and the selection where they were.
vim.keymap.set("n", "J", "mzJ`z", { silent = true, desc = "Join lines" })
vim.keymap.set("x", "<", "<gv", { silent = true })
vim.keymap.set("x", ">", ">gv", { silent = true })

-- Centre the viewport on big jumps.
vim.keymap.set("n", "<C-d>", "<C-d>zz", { silent = true })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { silent = true })

-- A count still means real lines; a bare j/k walks the wrapped line.
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

vim.keymap.set("n", "<Esc>", function()
	vim.cmd.nohlsearch()
	vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { silent = true, desc = "Clear search highlight and multicursors" })

-- Move lines. Option-j/k belong to skhd (OmniWM focus / workspace), so
-- they never reach the terminal; visual J/K move the selection instead.
vim.keymap.set("x", "J", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { silent = true, desc = "Move selection down" })
vim.keymap.set("x", "K", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { silent = true, desc = "Move selection up" })

-- Quicker than the builtin ]b/[b, which stay available.
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { silent = true, desc = "Prev buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { silent = true, desc = "Next buffer" })

-- Close buffers
vim.keymap.set("n", "<leader>bd", function()
	Snacks.bufdelete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<leader>bo", function()
	Snacks.bufdelete.other()
end, { desc = "Delete other buffer" })

-- c_CTRL-R_CTRL-W pulls in the word under the cursor, so no feedkeys
-- dance. Lands on the cmdline with the cursor between the slashes.
vim.keymap.set("n", "<leader>rw", ":%s/\\<<C-r><C-w>\\>//gI<Left><Left><Left>", {
	desc = "Replace word under cursor",
})
