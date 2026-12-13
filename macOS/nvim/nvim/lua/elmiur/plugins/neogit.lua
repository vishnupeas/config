return {
	"NeogitOrg/neogit",
	cmd = "Neogit",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"sindrets/diffview.nvim",
		"nvim-telescope/telescope.nvim",
	},
	keys = {
		{ "<leader>gs", "<cmd>Neogit<cr>", desc = "Git status (neogit)" },
	},
	opts = {
		integrations = {
			diffview = true,
			telescope = true,
		},
		sections = {
			recent = { folded = false },
		},
	},
}
