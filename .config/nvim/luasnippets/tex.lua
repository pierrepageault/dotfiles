-- Snippets LuaSnip (format Lua) pour LaTeX.
-- Chargés par `require("luasnip.loaders.from_lua").lazy_load()` dans init.lua.
--
-- Pourquoi du Lua et pas du JSON (comme snippets/latex.json) ?
-- Un snippet ne remplace normalement que son déclencheur : dans « question ref »,
-- valider le snippet `ref` efface « ref » et rien d'autre. L'espace tapée avant
-- reste, et un snippet JSON « ~\ref{$1} » donnerait « question ~\ref{} »
-- (espace normale + insécable : la ligne peut encore être coupée avant le ~).
-- Le format JSON ne sait que décrire du texte à insérer. En Lua, l'option
-- `resolveExpandParams` permet de choisir la zone effacée (`clear_region`) :
-- on l'étend vers la gauche pour y inclure l'espace, remplacée par « ~ ».
-- blink.cmp respecte cette zone quand on valide le snippet dans le menu.

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node

-- Renvoi précédé d'une espace insécable.
-- On tape « question ref », on choisit le snippet dans le menu, et on obtient
-- « question~\ref{|} » : l'espace (ou les espaces) devant « ref » est remplacée
-- par « ~ ». En début de ligne ou après « ( », pas de « ~ ».
local function renvoi(cmd)
	return s({
		trig = cmd,
		desc = "\\" .. cmd .. "{} précédé d'une espace insécable",
		resolveExpandParams = function(_, line_to_cursor, matched_trigger)
			local before = line_to_cursor:sub(1, #line_to_cursor - #matched_trigger)
			local spaces = before:match("%s+$")
			local row = vim.api.nvim_win_get_cursor(0)[1] - 1
			if spaces and #spaces < #before then
				-- efface aussi les espaces, et met un « ~ » à la place
				return {
					trigger = matched_trigger,
					captures = { "~" },
					clear_region = {
						from = { row, #before - #spaces },
						to = { row, #line_to_cursor },
					},
				}
			end
			return { trigger = matched_trigger, captures = { "" } }
		end,
	}, {
		f(function(_, snip)
			return snip.captures[1] or ""
		end),
		t("\\" .. cmd .. "{"),
		i(1),
		t("}"),
		i(0),
	})
end

local snippets = {
	renvoi("ref"),
	renvoi("eqref"),
	-- box : \framebox{$…$} en mode texte, \boxed{…} en mode maths (voir lua/mathzone.lua)
	require("mathzone").box(),
}

-- fd / df (indice, exposant) et CC (\mathbb{C}) automatiques, seulement en mode maths
-- (voir lua/mathzone.lua)
local autosnippets = require("mathzone").snippets_auto_maths()

-- dm : formule centrée \[ … \], automatique seulement en début de ligne
-- (espaces d'indentation permis) : condition `line_begin` fournie par LuaSnip.
table.insert(
	autosnippets,
	ls.parser.parse_snippet({
		trig = "dm",
		desc = "Display math",
		snippetType = "autosnippet",
		condition = require("luasnip.extras.conditions.expand").line_begin,
	}, "\\\\[\n\t${1:${TM_SELECTED_TEXT}}\n\\\\]$0")
)

return snippets, autosnippets
