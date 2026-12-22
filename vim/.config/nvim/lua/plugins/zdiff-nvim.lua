return {
	"martindur/zdiff.nvim", -- https://github.com/martindur/zdiff.nvim
	config = function()
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("zdiff_keymaps", { clear = true }),
			pattern = "zdiff",
			callback = function(event)
				local opts = { buffer = event.buf, silent = true }

				vim.keymap.set("n", "o", "<cmd>ZdiffOpen<cr>", opts)
				vim.keymap.set("n", "<CR>", "<cmd>ZdiffToggle<cr>", opts)
				vim.keymap.set("n", "q", "<cmd>bdelete<cr>", opts)
				vim.keymap.set("n", "r", "<cmd>ZdiffRefresh<cr>", opts)
				vim.keymap.set("n", "m", function()
					if vim.b[event.buf].zdiff.base == "" then
						vim.cmd("Zdiff main")
					else
						vim.cmd("Zdiff")
					end
				end, opts)
				vim.keymap.set("n", "?", "<cmd>help zdiff<cr>", opts)
				vim.keymap.set("n", "gy", function()
					local row = vim.api.nvim_win_get_cursor(0)[1]
					require("custom.zdiff-yank").yank(row, row)
				end, opts)
				vim.keymap.set(
					"x",
					"gy",
					":<C-u>lua require('custom.zdiff-yank').yank(vim.fn.line(\"'<\"), vim.fn.line(\"'>\"))<CR>",
					opts
				)
			end,
		})

		vim.keymap.set("n", "<leader>zd", ":Zdiff<cr>", { desc = "Zdiff (uncommitted)" })
		vim.keymap.set("n", "<leader>zD", ":Zdiff main<cr>", { desc = "Zdiff (vs main)" })
	end,
}
