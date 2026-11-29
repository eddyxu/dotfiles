local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- Scope: light editing of config files (lua, toml, yaml, json, shell, markdown).
-- No LSP / completion / snippets; those were for writing code and have been removed.
require("lazy").setup({
	-- style
	{ "catppuccin/nvim", name = "catppuccin", priority = 1000 },
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
	},
	{
		"nanozuki/tabby.nvim",
		event = "VimEnter",
		dependencies = "nvim-tree/nvim-web-devicons",
	},
	-- navigation
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-tree/nvim-web-devicons",
			"MunifTanjim/nui.nvim",
		},
	},
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("fzf-lua").setup({})
		end,
	},
	-- syntax highlighting for config formats
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			-- main branch: parsers are built with the tree-sitter CLI (brew "tree-sitter-cli")
			require("nvim-treesitter").install({ "lua", "vim", "vimdoc", "bash", "json", "toml", "yaml", "markdown" })
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					if pcall(vim.treesitter.start, args.buf) then
						vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},
})

-- General setup

-- vim
vim.o.encoding = "utf-8"
vim.o.number = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.tabstop = 4
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = "*",
	callback = function()
		-- skip read-only / special buffers (E21), and keep cursor + search register intact
		if not vim.bo.modifiable then
			return
		end
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

vim.keymap.set("n", "<c-c>", "<ESC>:Neotree toggle<cr>")

-- style
vim.opt.showtabline = 2
vim.opt.termguicolors = true
vim.cmd.colorscheme("catppuccin")
require("lualine").setup({
	options = { theme = "nord" },
})

-- # fzf
vim.keymap.set("n", "<c-P>",
	"<cmd>lua require('fzf-lua').files()<CR>", { silent = true })
vim.keymap.set("n", "<c-L>",
	"<cmd>lua require('fzf-lua').live_grep_native()<CR>", { silent = true })
