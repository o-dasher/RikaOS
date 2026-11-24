return {
	settings = {
		texlab = {
			chktex = {
				onOpenAndSave = true,
			},
			forwardSearch = {
				executable = "zathura",
				args = { "--synctex-forward", "%l:1:%f", "%p" },
			},
		},
	},
}
