-- ============================================================
-- live-preview.nvim : aperçu Markdown en direct dans le navigateur
-- https://github.com/brianhuster/live-preview.nvim
--
-- Écrit en Lua, sans Node.js ni Deno. Formules rendues avec KaTeX
-- ($...$, $$...$$) et diagrammes Mermaid.
--
--   <leader>mp           lancer / arrêter l'aperçu (raccourci, voir en bas)
--   :LivePreview start   ouvrir le fichier courant dans le navigateur
--   :LivePreview close   arrêter l'aperçu
--   :LivePreview pick    choisir un fichier à prévisualiser (Telescope)
--
-- Fichiers pris en charge (selon l'extension) : .md, .markdown, .html, .adoc.
-- Pas les .qmd : pour eux, utiliser « quarto preview fichier.qmd ».
-- Diagnostic : :checkhealth livepreview
-- Pour annuler : supprimer ce fichier, puis
-- :lua vim.pack.del({ "live-preview.nvim" })
-- ============================================================

vim.pack.add({ "https://github.com/brianhuster/live-preview.nvim" })

require("livepreview.config").set({
	-- Racine du serveur = dossier du fichier prévisualisé : les images en
	-- chemin relatif (![](png/figure.png)) s'affichent quel que soit le
	-- dossier depuis lequel Neovim a été lancé.
	dynamic_root = true,
	-- Le navigateur suit le défilement dans Neovim
	sync_scroll = true,
	-- Sélecteur utilisé par :LivePreview pick
	picker = "telescope",
})

-- <leader>mp : lancer l'aperçu, ou l'arrêter s'il tourne déjà
vim.keymap.set("n", "<leader>mp", function()
	if require("livepreview").is_running() then
		vim.cmd("LivePreview close")
	else
		vim.cmd("LivePreview start")
	end
end, { desc = "[M]arkdown : a[P]erçu dans le navigateur" })
require("which-key").add({ { "<leader>m", group = "[M]arkdown" } })
