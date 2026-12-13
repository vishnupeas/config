return {
	"sindrets/diffview.nvim",
	cmd = { "DiffviewOpen", "DiffviewFileHistory" },
	keys = {
		{
			"<leader>gd",
			function()
				if require("diffview.lib").get_current_view() then
					vim.cmd("DiffviewClose")
				else
					vim.cmd("DiffviewOpen")
				end
			end,
			desc = "Git diff view toggle",
		},
		{ "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", desc = "Git file history" },
	},
	opts = {
		file_panel = {
			listing_style = "list",
		},
	},
}
