-- Vim regular-expression pieces shared by every table of conceal rules.
--
-- The rules are still Vim syntax items - Neovim has no Lua interface for
-- defining them - so what this module builds are Vim patterns, written in
-- Lua long strings so that a backslash is written once.

local M = {}

-- The two guards every word-shaped rule carries. Ordinary identifiers, unlike
-- the reserved quantifiers in words.lua, turn up inside qualified names.
--
--   pre      not preceded by a dot. A LEADING dot can only be a qualifier
--            separator, so this alone kills `a.Verum.b` and `Nat.Verum`.
--   post     after the name allow apostrophes, then refuse an identifier
--            character or a dot that starts one. That draws three lines at
--            once: `beta'` is drawn and `beta'x` is not; `beta_conv` and
--            `betax` are not; and a TRAILING dot stays ambiguous as it is in
--            Rocq, where `.` before whitespace ends a sentence - so
--            `Lemma l : Verum.` is drawn - while `.` before an identifier
--            character separates a qualifier and is not.
--   setpost  the same, minus the qualifier half. It is used by the type and
--            number-set names in sets.lua and by nothing else, because there
--            the word before the dot IS the type: Rocq's convention is that
--            the operations on a type live in a module of the same name, so
--            `Nat.add` and `Integer.add` are reached through the very word
--            being drawn. `alpha.b` is not the same shape - there `alpha`
--            names a module that happens to be spelled like a letter - so the
--            constants and the Greek letters keep the stricter guard.
--
-- post needs a lookahead rather than a plain \>, because an apostrophe is in
-- 'iskeyword' here and `beta'` is therefore ONE word to Vim.
--
-- A module name is drawn like any other occurrence of the word: `Module Nat.`,
-- `End Nat.`, `Import List.` and `Export Integer.` all show the symbol. No
-- guard here is involved; what makes the first two reachable is a correction
-- to Coqtail's module and section regions in coqtail.lua.
M.pre = [[\.\@<!\<]]
M.post = [[\%('*\%(\k\|\.\k\)\@!\)\@=]]
M.setpost = [[\%('*\k\@!\)\@=]]

-- An ordinary identifier between the two guards.
function M.word(name)
  return M.pre .. name .. M.post
end

-- A spelling matched character for character: under 'magic' only these are
-- special. `<`, `>`, `|` and `-` are plain characters on their own.
function M.literal(text)
  return vim.fn.escape(text, [=[\.*$^~[]]=])
end

-- The characters of a guard as a collection. Inside brackets only these four
-- are special, and each is made literal with a backslash.
local function collection(chars)
  return "[" .. vim.fn.escape(chars, [=[\]^-]=]) .. "]"
end

-- Neither guard consumes anything: each only looks at the character next to
-- the match. An empty set of characters is no guard at all.
function M.not_preceded_by(chars)
  if chars == nil or chars == "" then
    return ""
  end
  return [[\%(]] .. collection(chars) .. [[\)\@<!]]
end

function M.not_followed_by(chars)
  if chars == nil or chars == "" then
    return ""
  end
  return [[\%(]] .. collection(chars) .. [[\)\@!]]
end

-- Not followed by this exact text ending a word: `List` steps aside for
-- `List.Plus` but not for `List.Pluses`.
function M.not_followed_by_word(text)
  return [[\%(]] .. M.literal(text) .. [['*\k\@!\)\@!]]
end

-- An operator drawn only with whitespace, or a line edge, on BOTH sides:
-- `A [[ B` is drawn, `A[[B` and the `]]` closing `f [g [x]]` are not. Each
-- lookaround reads one character, and the lookbehind is bounded to one byte,
-- which keeps Vim on its fast engine.
function M.spaced(text)
  return [[\%(^\|\s\)\@1<=]] .. M.literal(text) .. [[\%(\s\|$\)\@=]]
end

-- A name that begins with a backslash, such as `\infty`. The backslash is its
-- leading guard - nothing else in the tables starts with one followed by a
-- letter - and the end of the word its trailing one, which keeps a longer name
-- beginning the same way whole: `\in` against `\intersection`, `\triangle`
-- against `\triangledown`.
function M.backslash_word(name)
  if not name:match("^\\[%w_]+$") then
    error("rocq_conceal: not a backslash word: " .. name, 2)
  end
  return M.literal(name) .. [[\>]]
end

-- A backslash name that stands for an identifier rather than an operator:
-- the Greek letters and the Hebrew cardinals. Its trailing guard is
-- pattern.post instead of a bare word end, so apostrophes after it are left
-- standing - `\alpha'` is the letter with a prime - and `\alpha.b` stays as
-- written like any qualified name.
function M.backslash_identifier(name)
  if not name:match("^\\[%w_]+$") then
    error("rocq_conceal: not a backslash identifier: " .. name, 2)
  end
  return M.literal(name) .. M.post
end

return M
