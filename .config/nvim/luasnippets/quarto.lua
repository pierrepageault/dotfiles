-- Snippets LuaSnip (format Lua) pour Markdown/Quarto.
-- box : \framebox{$…$} en mode texte, \boxed{…} en mode maths (voir lua/mathzone.lua).
-- En Quarto, \framebox n'est rendu qu'en sortie PDF ; \boxed marche aussi en HTML (MathJax).
-- fd / df (indice, exposant) et CC (\mathbb{C}) automatiques, seulement en mode maths.
local ls = require("luasnip")

local autosnippets = require("mathzone").snippets_auto_maths()

-- dm : formule centrée $$ … $$, automatique seulement en début de ligne
-- (espaces d'indentation permis) : condition `line_begin` fournie par LuaSnip.
table.insert(
	autosnippets,
	ls.parser.parse_snippet({
		trig = "dm",
		desc = "Display math",
		snippetType = "autosnippet",
		condition = require("luasnip.extras.conditions.expand").line_begin,
	}, "\\$\\$\n\t${1:${TM_SELECTED_TEXT}}\n\\$\\$$0")
)

return { require("mathzone").box() }, autosnippets
