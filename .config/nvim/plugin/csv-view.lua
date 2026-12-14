-- A comfortable CSV/TSV editing plugin for Neovim.

vim.pack.add({ "https://github.com/hat0uma/csvview.nvim" })

require("csvview").setup({
	keymaps = {
		-- Sélection de champs en mode opérateur/visuel
		textobject_field_inner = { "if", mode = { "o", "x" } },
		textobject_field_outer = { "af", mode = { "o", "x" } },
		-- Navigation façon Excel :
		-- Tab / S-Tab : champ suivant / précédent
		-- Enter / S-Enter : ligne suivante / précédente
		jump_next_field_end = { "<Tab>", mode = { "n", "v", "i" } },
		jump_prev_field_end = { "<S-Tab>", mode = { "n", "v", "i" } },
	},
	view = {
		header_lnum = 1, -- ← force la ligne 1 comme en-tête
		sticky_header = {
			enabled = true,
			separator = "─", -- ligne de séparation sous l'en-tête figé
		},
		sticky_columns = {
			enabled = true,
			count = 1, -- nombre de colonnes épinglées depuis la gauche
			separator = "│", -- séparateur optionnel au bord des colonnes gelées
		},
	},
})
