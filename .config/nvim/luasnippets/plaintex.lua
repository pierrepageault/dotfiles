-- Les fichiers .tex sans \documentclass sont souvent détectés comme « plaintex » :
-- on y charge les mêmes snippets que pour LaTeX.
return dofile(vim.fn.stdpath("config") .. "/luasnippets/tex.lua")
