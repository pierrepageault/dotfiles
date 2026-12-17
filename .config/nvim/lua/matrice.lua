-- Saisie « intelligente » des tableaux LaTeX à « & » : matrices (pmatrix,
-- bmatrix, vmatrix, matrix, pNiceMatrix…), array, cases (cases, dcases…) et
-- align (align, align*, aligned, alignat, flalign, split), en LaTeX comme en Quarto.
--
-- Dans un de ces environnements, la touche Entrée (quand aucune suggestion du
-- menu de complétion n'est sélectionnée) :
--   * termine la ligne par « \\ » et prépare la suivante avec autant de cases
--     que la ligne courante : « ▮ & ▮ & ▮ », Tab / Maj+Tab pour passer de
--     l'une à l'autre (snippet LuaSnip) ;
--   * sur une ligne vide (seulement des « & »), supprime cette ligne, retire le
--     « \\ » de la précédente et place le curseur après \end{…} : on sort ;
--   * dans les deux cas, aligne les « & » de toutes les lignes de
--     l'environnement (voir `aligner`).
-- Ailleurs, Entrée garde son comportement normal.
--
-- Branché dans la configuration de blink.cmp (init.lua, touche <CR>).

local M = {}

local FILETYPES = { tex = true, plaintex = true, markdown = true, quarto = true }
local MAX_LIGNES = 200 -- jusqu'où on cherche le \begin{…} et le \end{…}

-- Environnements concernés :
--   * tous ceux qui finissent par matrix/Matrix (pmatrix, pNiceMatrix…) ;
--   * tous ceux qui finissent par array/Array (array, NiceArray…) ;
--   * tous ceux qui finissent par cases (cases, dcases, rcases…) ;
--   * la famille align : align, align*, aligned, alignat, alignedat, flalign, split.
local function est_concerne(nom)
	nom = nom:gsub("%*$", "")
	return nom:match("[mM]atrix$") ~= nil
		or nom:match("[aA]rray$") ~= nil
		or nom:match("cases$") ~= nil
		or nom:match("^align") ~= nil
		or nom == "flalign"
		or nom == "split"
end

--- Environnement ouvert le plus interne au curseur : nom et ligne (base 1)
--- de son \begin, ou nil. On lit les \begin/\end du texte avant le curseur.
local function environnement_courant()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local debut = math.max(1, row - MAX_LIGNES)
	local lignes = vim.api.nvim_buf_get_lines(0, debut - 1, row, false)
	lignes[#lignes] = lignes[#lignes]:sub(1, col)
	local pile = {}
	for k, ligne in ipairs(lignes) do
		ligne = ligne:gsub("%%.*", "") -- commentaires (approximatif : ignore \%)
		for type, nom in ligne:gmatch("\\(%a+)%s*{([^}]+)}") do
			if type == "begin" then
				table.insert(pile, { nom = nom, ligne = debut + k - 1 })
			elseif type == "end" and #pile > 0 and pile[#pile].nom == nom then
				table.remove(pile)
			end
		end
	end
	return pile[#pile]
end

--- Ligne (base 1) du \end{…} de l'environnement, ou nil s'il n'est pas fermé.
local function ligne_de_fin(env)
	local fin = "\\end{" .. env.nom .. "}"
	local lignes = vim.api.nvim_buf_get_lines(0, env.ligne, env.ligne + MAX_LIGNES, false)
	for k, ligne in ipairs(lignes) do
		if ligne:find(fin, 1, true) then
			return env.ligne + k
		end
	end
end

--- Découpe un texte aux « & » non échappés (pas « \& »).
local function decouper(texte)
	local cases, debut = {}, 1
	local pos = texte:find("&", 1, true)
	while pos do
		if texte:sub(pos - 1, pos - 1) ~= "\\" then
			table.insert(cases, texte:sub(debut, pos - 1))
			debut = pos + 1
		end
		pos = texte:find("&", pos + 1, true)
	end
	table.insert(cases, texte:sub(debut))
	return cases
end

--- Aligne les « & » des lignes de l'environnement, entre \begin et \end.
--- Il y a toujours une espace avant et après chaque « & » : « x & = 2 », « 1 & 2 ».
--- On ne touche pas aux lignes sans « & » (\hline…) ni aux lignes commentées,
--- et on ne fait rien si l'environnement en contient un autre (\begin imbriqué).
--- Indentation des lignes de l'environnement : celle de sa première ligne.
local function indentation_commune(env)
	local ligne = vim.api.nvim_buf_get_lines(0, env.ligne, env.ligne + 1, false)[1] or ""
	return ligne:match("^%s*")
end

local function aligner(env)
	local indentation = indentation_commune(env)
	local premiere = env.ligne + 1
	local derniere = (ligne_de_fin(env) or (vim.api.nvim_win_get_cursor(0)[1] + 1)) - 1
	if derniere < premiere then
		return
	end
	local lignes = vim.api.nvim_buf_get_lines(0, premiere - 1, derniere, false)

	local analyse, largeurs = {}, {}
	for k, ligne in ipairs(lignes) do
		if ligne:find("\\begin", 1, true) or ligne:find("\\end", 1, true) then
			return -- environnement imbriqué : on n'aligne pas
		end
		if not ligne:find("%", 1, true) and ligne:find("&", 1, true) then
			local corps = ligne:match("^%s*(.*)$")
			-- ce qui suit « \\ » (ex. « \hline », « [2pt] ») est gardé tel quel
			local fin_de_ligne = ""
			local p = corps:find("\\\\", 1, true)
			if p then
				fin_de_ligne = " " .. corps:sub(p):gsub("%s+$", "")
				corps = corps:sub(1, p - 1)
			end
			local cases = decouper(corps)
			for c, case in ipairs(cases) do
				cases[c] = (c > 1 and " " or "") .. vim.trim(case)
				if c < #cases then
					largeurs[c] = math.max(largeurs[c] or 0, vim.fn.strdisplaywidth(cases[c]))
				end
			end
			analyse[k] = { cases = cases, fin = fin_de_ligne }
		end
	end

	for k, a in pairs(analyse) do
		local morceaux = {}
		for c, case in ipairs(a.cases) do
			if c < #a.cases then
				local manque = largeurs[c] - vim.fn.strdisplaywidth(case)
				morceaux[c] = case .. string.rep(" ", manque) .. " "
			else
				morceaux[c] = case
			end
		end
		local nouvelle = (indentation .. table.concat(morceaux, "&") .. a.fin):gsub("%s+$", "")
		if nouvelle ~= lignes[k] then
			vim.api.nvim_buf_set_lines(0, premiere + k - 2, premiere + k - 1, false, { nouvelle })
		end
	end
end

local function sortir(row, env)
	local buf = 0
	-- retire la ligne vide et le « \\ » final de la ligne précédente
	vim.api.nvim_buf_set_lines(buf, row - 1, row, false, {})
	local prec = vim.api.nvim_buf_get_lines(buf, row - 2, row - 1, false)[1]
	prec = prec:gsub("%s*\\\\%s*$", "")
	vim.api.nvim_buf_set_lines(buf, row - 2, row - 1, false, { prec })
	vim.api.nvim_win_set_cursor(0, { row - 1, #prec })
	aligner(env)
	-- curseur à la fin de la ligne \end{…}
	local fin = ligne_de_fin(env)
	if fin then
		vim.api.nvim_win_set_cursor(0, { fin, #vim.fn.getline(fin) })
	end
end

local function nouvelle_ligne(row, env)
	aligner(env)
	local ligne = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
	local contenu = ligne:gsub("%s+$", "")
	if not contenu:match("\\\\$") then
		contenu = contenu .. " \\\\"
	end
	local indentation = indentation_commune(env)
	vim.api.nvim_buf_set_lines(0, row - 1, row, false, { contenu, indentation })
	vim.api.nvim_win_set_cursor(0, { row + 1, #indentation })

	-- cases de la nouvelle ligne : « $1 & $2 & $3 »
	local cases = {}
	for k = 1, #decouper((ligne:gsub("\\\\.*$", ""))) do
		cases[k] = "$" .. k
	end
	require("luasnip").lsp_expand(table.concat(cases, " & "))
end

--- Environnement concerné où se trouve le curseur, ou nil.
local function environnement_concerne()
	if not FILETYPES[vim.bo.filetype] then
		return nil
	end
	local env = environnement_courant()
	if env and est_concerne(env.nom) then
		return env
	end
end

--- Vrai si le curseur est dans un environnement concerné. Sert à blink.cmp
--- (init.lua) : on n'y présélectionne rien dans le menu, pour qu'Entrée crée
--- une ligne au lieu de valider la 1re suggestion (choisir avec Bas / Ctrl-n,
--- puis Entrée).
function M.dans_matrice()
	return environnement_concerne() ~= nil
end

--- Appelée par blink.cmp sur <CR> quand aucune suggestion n'est sélectionnée.
--- Renvoie true si Entrée a été prise en charge ici, false sinon.
function M.entree()
	local env = environnement_concerne()
	if not env then
		return false
	end
	local row = vim.api.nvim_win_get_cursor(0)[1]
	if row == env.ligne then
		return false -- sur la ligne du \begin{…} : Entrée normale
	end
	local ligne = vim.api.nvim_get_current_line()
	local vide = ligne:gsub("\\\\%s*$", ""):match("^[%s&]*$") ~= nil
	if vide and row - 1 == env.ligne then
		return false -- première ligne encore vide : Entrée normale
	end

	-- la touche est gérée dans une « expr mapping » : on modifie le texte
	-- juste après, hors de ce contexte
	vim.schedule(function()
		require("blink.cmp").hide() -- ferme le menu s'il était ouvert
		local ls = require("luasnip")
		if ls.get_active_snip() then
			ls.unlink_current() -- Tab ne doit plus revenir dans la ligne d'avant
		end
		if vide then
			sortir(row, env)
		else
			nouvelle_ligne(row, env)
		end
	end)
	return true
end

return M
