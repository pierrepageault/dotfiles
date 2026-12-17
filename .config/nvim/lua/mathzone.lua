-- Détection du mode maths (LaTeX et Quarto/Markdown) avec Treesitter,
-- et snippets qui en dépendent. Utilisé par les fichiers de ~/.config/nvim/luasnippets/.

local M = {}

-- Les .tex sans \documentclass sont détectés comme « plaintex » : Treesitter
-- n'a pas d'analyseur pour ce type, on leur fait utiliser celui de LaTeX.
vim.treesitter.language.register("latex", "plaintex")

-- Éléments Treesitter qui correspondent à une formule :
-- $…$, \(…\), \[…\], environnements align, equation… (LaTeX),
-- $…$ et $$…$$ (Markdown/Quarto).
local MATH = {
	inline_formula = true,
	displayed_equation = true,
	math_environment = true,
	latex_block = true,
}

--- Vrai si la position (row, col), comptée à partir de 0, est en mode maths.
--- Un \text{…} à l'intérieur d'une formule compte comme du texte.
function M.in_math(row, col)
	local ok, parser = pcall(vim.treesitter.get_parser, 0)
	if not ok or not parser then
		return false
	end
	parser:parse({ row, row + 1 }) -- analyse à jour, injections comprises
	local node = vim.treesitter.get_node({ pos = { row, col }, ignore_injections = false })
	while node do
		local type = node:type()
		if type == "text_mode" then
			return false
		end
		if MATH[type] then
			return true
		end
		node = node:parent()
	end
	return false
end

--- Snippet « box » : \framebox{$…$} en mode texte, \boxed{…} en mode maths.
--- Le mode est déterminé à l'endroit où l'on a tapé « box ».
function M.box()
	local ls = require("luasnip")
	local s, t, i, d, sn = ls.snippet, ls.text_node, ls.insert_node, ls.dynamic_node, ls.snippet_node

	return s({
		trig = "box",
		desc = "Encadrer : \\framebox{$…$} (texte) ou \\boxed{…} (maths)",
		resolveExpandParams = function(_, line_to_cursor, matched_trigger)
			local row = vim.api.nvim_win_get_cursor(0)[1] - 1
			local col = #line_to_cursor - #matched_trigger
			return {
				trigger = matched_trigger,
				captures = { M.in_math(row, col) and "maths" or "texte" },
			}
		end,
	}, {
		d(1, function(_, snip)
			-- texte sélectionné avant l'expansion (touche Tab), comme TM_SELECTED_TEXT
			local selection = snip.env.LS_SELECT_DEDENT or {}
			if #selection == 0 then
				selection = ""
			end
			if snip.captures[1] == "maths" then
				return sn(nil, { t("\\boxed{"), i(1, selection), t("}") })
			end
			return sn(nil, { t("\\framebox{$"), i(1, selection), t("$}") })
		end),
		i(0),
	})
end

--- Snippet automatique qui ne se déclenche qu'en mode maths.
--- `corps` s'écrit comme dans les fichiers JSON (syntaxe VS Code).
--- `colle` = true : il se déclenche aussi collé à un mot (« xdf » → « x^{} »),
--- sinon seulement en début de mot (comme les snippets JSON par défaut).
local function auto_maths(trig, corps, desc, colle)
	local ls = require("luasnip")
	return ls.parser.parse_snippet({
		trig = trig,
		desc = desc,
		wordTrig = not colle,
		snippetType = "autosnippet",
		condition = function(line_to_cursor, matched_trigger)
			local row = vim.api.nvim_win_get_cursor(0)[1] - 1
			return M.in_math(row, #line_to_cursor - #matched_trigger)
		end,
	}, corps)
end

--- Snippets automatiques réservés au mode maths :
---   * fd / df : indice et exposant (dans le texte, « pdf » reste « pdf ») ;
---   * CC : \mathbb{C} (« \input{CCINP… » n'est plus modifié).
function M.snippets_auto_maths()
	return {
		auto_maths("fd", "_{${1:${TM_SELECTED_TEXT}}}$0", "indice _{…}", true),
		auto_maths("df", "^{${1:${TM_SELECTED_TEXT}}}$0", "exposant ^{…}", true),
		auto_maths("CC", "\\mathbb{C}$0", "C (mathbb)"),
	}
end

return M
