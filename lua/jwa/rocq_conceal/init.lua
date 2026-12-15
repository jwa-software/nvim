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
--     wraps most terms in one. The conceal rules use containedin= to reach
--     those terms without redefining Coqtail's regions.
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

local M = {}

-- Source, goals and info load different grammars. Read their syntax groups
-- once per load: consulting the large @rocqConceals exclusion in every rule
-- during a redraw can exhaust 'redrawtime'. Only grammar groups can host a
-- conceal, so generated rules cannot nest inside one another on reload.
local function containment()
  -- coqtail.lua defines these additional parents after this list is built.
  -- Its rocqNotImplies can also occur inside a string and must stay literal.
  local parents = { "rocqModName", "rocqModDot", "rocqNotationDot" }
  for line in vim.fn.execute("syntax list"):gmatch("[^\n]+") do
    local group = line:match("^([%w_]+)%s+xxx")
    if group and (group:match("^coq") or group:match("^elpi"))
        and group ~= "coqString" and group ~= "coqNotationString" then
      table.insert(parents, group)
    end
  end
  return "containedin=" .. table.concat(parents, ",")
end

local function each(rows, define)
  for _, row in ipairs(rows) do
    define(row)
  end
end

function M.apply()
  local emitter = emit.new(containment())

  coqtail.module_name()
  coqtail.not_implies()

  each(sets.types, function(s) emitter:set(s) end)
  emitter:fixed_list() -- The full notation takes precedence over \List.
  require("jwa.rocq_conceal.heterogeneous").apply()
  each(arrows, function(s) emitter:set(s) end)

  each(operators, function(row) emitter:match(row) end)
  each(latex.symbols, function(row) emitter:match(row) end)
  each(greek, function(row) emitter:match(row) end)
  emitter:indexed_tau()

  coqtail.corrections()
end

return M
