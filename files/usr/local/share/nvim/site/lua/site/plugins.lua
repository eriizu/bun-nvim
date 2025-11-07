local function config_telescope()
	local actions = require("telescope.actions")
	require("telescope").setup({
		defaults = {
			mappings = {
				i = {
					["<esc>"] = actions.close,
				},
			},
			sorting_strategy = "ascending",
			layout_strategy = "horizontal",
			layout_config = {
				prompt_position = "top",
			},
			file_ignore_patterns = {
				"node_modules",
				"*.o",
				"*.out",
				"#*#",
				"*~"
			}
		},
	})
	require("telescope").load_extension("ui-select")
end

local function config_ts()
	require("nvim-treesitter.configs").setup({
		-- Automatically install missing parsers when entering buffer
		-- Recommendation: set to false if you don't have `tree-sitter` CLI installed locally
		auto_install = false,

		indent = { enable = function(lang, buf)
			if (lang == "javascript") then
				return true
			end
			return false
		end
		},
		highlight = {
			enable = true,

			-- Or use a function for more flexibility, e.g. to disable slow treesitter highlight for large files
			disable = function(lang, buf)
				if (lang == "gitcommit") then
					return true
				end
				if (lang == "sql") then
					return true
				end
				local max_filesize = 100 * 1024 -- 100 KB
				local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
				if ok and stats and stats.size > max_filesize then return true end
			end,

			-- Setting this to true will run `:h syntax` and tree-sitter at the same time.
			-- Set this to `true` if you depend on 'syntax' being enabled (like for indentation).
			-- Using this option may slow down your editor, and you may see some duplicate highlights.
			-- Instead of true it can also be a list of languages
			additional_vim_regex_highlighting = false,
		},
		modules = {}
	})
end



return {
	{
		'echasnovski/mini.hipatterns',
		version = '*',
		lazy = false,
		config = function()
			local hipatterns = require('mini.hipatterns')
			hipatterns.setup({
				highlighters = {
					-- Highlight standalone 'FIXME', 'HACK', 'TODO', 'NOTE'
					-- fixme     = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
					-- hack      = { pattern = '%f[%w]()HACK()%f[%W]', group = 'MiniHipatternsHack' },
					-- todo      = { pattern = '%f[%w]()TODO()%f[%W]', group = 'MiniHipatternsTodo' },
					-- note      = { pattern = '%f[%w]()NOTE()%f[%W]', group = 'MiniHipatternsNote' },

					-- Highlight hex color strings (`#rrggbb`) using that color
					hex_color = hipatterns.gen_highlighter.hex_color(),
				},
			})
		end
	},
	{
		'echasnovski/mini.comment', version = '*',
		lazy = false,
		config = function()
			local comment = require("mini.comment")
			comment.setup()
		end
	},
	{
		"sbdchd/neoformat",
		lazy = true,
		keys = {
			{
				"<leader>rn", ":Neoformat<cr>", desc = "refactor format"
			}
		}
	},
	{
		'stevearc/oil.nvim',
		lazy = false,
		opts = {
			view_options = {
				sort = {
					{ "name", "asc" }
				}
			}
		},
		-- Optional dependencies
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{
				"<leader>-",
				function()
					vim.cmd("Oil")
				end,
				desc = "Oil open parent dir"
			}
		}
	},
	{
		"eriizu/gruvbox-material",
		branch = "custom_v2",
		lazy = false,
		enabled = true,
		config = function()
			vim.g.gruvbox_material_background = "medium"
			vim.g.gruvbox_material_foreground = "material"
			vim.g.gruvbox_material_transparent_background = 1
			vim.g.gruvbox_material_better_performance = 1
			vim.g.gruvbox_material_dim_inactive_windows = 0
			vim.g.gruvbox_material_enable_italic = 1
			vim.g.gruvbox_material_enable_bold = 0
			vim.opt.termguicolors = true
			vim.cmd([[colorscheme gruvbox-material]])
		end
	},
	{
		"nvim-telescope/telescope-ui-select.nvim",
		{
			"nvim-telescope/telescope.nvim",
			lazy = true,
			tag = "0.1.5",
			dependencies = { 'nvim-lua/plenary.nvim' },
			config = config_telescope,
			keys = {
				{
					"<leader>ff",
					function()
						require("telescope.builtin").find_files()
					end,
					desc = "[f]ind [f]iles"
				},
				{
					"<leader>fF",
					function()
						require("telescope.builtin").find_files({ hidden = true })
					end,
					desc = "[f]ind hidden files"
				},
				{
					"<leader>fr",
					function()
						require("telescope.builtin").git_files()
					end,
					desc = "[f]ind [r]epository files"
				},
				{
					"<leader>fg",
					function()
						require("telescope.builtin").live_grep()
					end,
					desc = "live grep"
				},
				{
					"<leader>fb",
					function()
						require("telescope.builtin").buffers()
					end,
					desc = "[f]ind [b]uffer"
				},
				{
					"<leader>fh",
					function()
						require("telescope.builtin").help_tags()
					end,
					desc = "[f]ind [h]elp"
				},
				{
					"<leader>sd",
					function()
						require("telescope.builtin").find_files()
					end,
					desc = "[s]ymbols [d]ocument"
				},
				{
					"<leader>sw",
					function()
						require("telescope.builtin").find_files()
					end,
					desc = "[s]ymbols [w]orkspace"
				},
			}
		},
	},
	{
		"folke/todo-comments.nvim",
		lazy = false,
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			signs = false,
			colors = {
				error = { "DiagnosticError", "ErrorMsg", "#ea6962" },
				warning = { "DiagnosticWarn", "WarningMsg", "#d8a657" },
				info = { "DiagnosticInfo", "#7daea3" },
				hint = { "DiagnosticHint", "#89b482" },
				default = { "Identifier", "#d3869b" },
				test = { "Identifier", "#d3869b" }
			},
		},
		{
			"nvim-treesitter/nvim-treesitter",
			version = false,
			event = { "BufReadPost", "BufNewFile" },
			build = function()
				require("nvim-treesitter.install").update({ with_sync = true })
			end,
			config = config_ts
		}

	}, 
	{ "rstacruz/vim-closer", lazy = false },
	{
		"folke/which-key.nvim",
		lazy = false,
		config = function()
			vim.o.timeout = true
			vim.o.timeoutlen = 2000
			require("which-key").setup({})
		end,
	},
}

