-- ============================================================
-- Fichiers Quarto (.qmd) : même traitement que le Markdown
--
-- Neovim donne aux .qmd le type de fichier « quarto », pour lequel il
-- n'existe pas d'analyseur treesitter dédié. On utilise celui du Markdown,
-- qui gère aussi la coloration des blocs de code ```{python}.
--
-- Fichiers associés :
--   ftplugin/quarto.lua : reprend les réglages de ftplugin/markdown.lua
--   plugin/panache.lua  : le serveur panache gère déjà le type « quarto »
-- Pour annuler : supprimer ce fichier et ftplugin/quarto.lua.
-- ============================================================

-- Analyseur treesitter Markdown pour le type « quarto »
vim.treesitter.language.register("markdown", "quarto")

-- Analyseur Python, pour colorer les blocs ```{python}
require("nvim-treesitter").install({ "python" })
