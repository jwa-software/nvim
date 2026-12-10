-- Symbol concealing for Rocq. Display only: 'conceallevel' is a window option,
-- so the file on disk, the buffer, grep and the git diff are all untouched.
--
-- apply() defines the syntax items. It is called from after/syntax/coq.lua
-- for a source buffer, and from after/syntax/coq-goals.lua and coq-infos.lua
-- for Coqtail's Goal and Info panels, so every rule applies to all three;
-- b:current_syntax tells them apart where that matters (coqtail.lua). The
-- window options and :RocqConceal / :RocqUnconceal are in
-- after/ftplugin/coq.lua; docs/keymappings/lsp/rocq.md has the full table and
-- the reasoning behind what is in it and what is deliberately not.
--
-- The tables are data, one module each:
--
--   words.lua      reserved words, as :syntax keyword
--   operators.lua  ASCII operators and the named constants, with the
--                  backslash-word operators of latex.lua and the %nat_fast
--                  literals of nat_fast.lua in their place
--   latex.lua      backslash words
--   greek.lua      the Greek letter names
--   sets.lua       names drawn as several glyphs
--   arrows.lua     the horizontal arrows, two cells wide
--
-- pattern.lua builds the Vim patterns they use, emit.lua turns rows into
-- syntax items, and coqtail.lua holds the corrections to Coqtail's own syntax.
--
-- Two engine rules shape all of it, and both cost a version before they were
-- understood:
--
--   * A region only matches the items its own contains= names, and Coqtail
--     wraps every interesting position in one. Without containedin=ALL a rule
--     is created, listed by :syntax list, and never fires.
--   * Keywords outrank matches whatever the definition order, and only another
--     keyword can override one.
--
-- Where two matches can begin at the same column, the one defined LAST wins,
-- so the order of definition below is part of the behaviour.

local arrows = require("jwa.rocq_conceal.arrows")
local coqtail = require("jwa.rocq_conceal.coqtail")
local emit = require("jwa.rocq_conceal.emit")
local greek = require("jwa.rocq_conceal.greek")
local latex = require("jwa.rocq_conceal.latex")
local operators = require("jwa.rocq_conceal.operators")
local sets = require("jwa.rocq_conceal.sets")
local words = require("jwa.rocq_conceal.words")

local M = {}

-- containedin=ALL, minus one group: a STRING. A notation string is the literal
-- spelling the parser accepts, so drawing `Notation "~ A"` as a symbol
-- misreports the very line that declares it - and that line is where a
-- reader goes to learn what to type. Comments keep their symbols: prose reads
-- better with them, and a comment claims nothing about what parses. Adding
-- `,coqComment` here is the whole change if that is ever wanted.
--
-- Two group names, because the two syntax files disagree about what a
-- notation's string is: the lexical file has one coqString, Coqtail gives a
-- notation its own coqNotationString. Naming both costs nothing.
--
-- And the conceal rules themselves, as a cluster (emit.lua says why), so
-- that `forall` cannot draw a second glyph inside `\forall`.
--
-- And rocqNotImplies (coqtail.lua), which may begin inside a string: the
-- struck-out arrow would otherwise begin inside IT there, at the same column,
-- and draw `-/>` in a notation string after all.
local CONTAINMENT = "containedin=ALLBUT,coqString,coqNotationString,rocqNotImplies,@"
  .. emit.CLUSTER

local function each(rows, define)
  for _, row in ipairs(rows) do
    define(row)
  end
end

function M.apply()
  local emitter = emit.new(CONTAINMENT)

  coqtail.module_name()
  coqtail.not_implies()

  each(sets.types, function(s) emitter:set(s) end)
  each(sets.structures, function(s) emitter:set(s) end)
  each(arrows, function(s) emitter:set(s) end)

  each(words, function(row) emitter:keyword(row) end)
  each(operators, function(row) emitter:match(row) end)
  each(latex.symbols, function(row) emitter:match(row) end)
  each(greek, function(row) emitter:match(row) end)

  coqtail.corrections()
end

return M
