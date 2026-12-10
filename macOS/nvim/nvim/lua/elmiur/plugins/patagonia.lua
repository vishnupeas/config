return {
	"vishnupeas/patagonia.nvim",
	dev = true, -- use ~/Packages/patagonia.nvim if present, else GitHub
	lazy = false,
	priority = 1000,
	opts = {
		transparent = true,
	},
	config = function(_, opts)
		require("patagonia").setup(opts)
		vim.cmd.colorscheme("patagonia")
	end,
}
