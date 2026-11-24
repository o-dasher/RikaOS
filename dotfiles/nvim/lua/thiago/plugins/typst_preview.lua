return {
	"typst-preview.nvim",
	ft = { "typst" },
	cmd = {
		"TypstPreview",
		"TypstPreviewToggle",
		"TypstPreviewStop",
		"TypstPreviewFollowCursor",
		"TypstPreviewFollowCursorToggle",
		"TypstPreviewSyncCursor",
	},
	keys = {
		{
			"<leader>tp",
			"<cmd>TypstPreviewToggle<cr>",
			ft = "typst",
			desc = "Toggle Typst preview",
		},
	},
	after = function()
		require("typst-preview").setup({})
	end,
}
