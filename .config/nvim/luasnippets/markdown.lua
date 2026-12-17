-- Snippets LuaSnip (format Lua) pour Markdown/Quarto.
-- box : \framebox{$…$} en mode texte, \boxed{…} en mode maths (voir lua/mathzone.lua).
-- En Quarto, \framebox n'est rendu qu'en sortie PDF ; \boxed marche aussi en HTML (MathJax).
return { require("mathzone").box() }
