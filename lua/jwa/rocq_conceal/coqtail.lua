-- Corrections to Coqtail's own parsing, rather than additions on top of it.
--
-- Every correction here is written against Coqtail's group names. Where one
-- applies only to Coqtail's file, it is skipped when the lexical syntax file
-- in syntax/ loaded instead (b:rocq_lexical_syntax), and the Goal and Info
-- panels are told apart from the source buffer by b:current_syntax.

local emit = require("jwa.rocq_conceal.emit")

local M = {}

local function current_syntax()
  return vim.b.current_syntax or ""
end

local function lexical()
  local flag = vim.b.rocq_lexical_syntax
  return flag ~= nil and flag ~= 0
end

local function coqtail_source()
  return current_syntax() == "coq" and not lexical()
end

-- The colour of a module or section name, which the corrected regions below
-- no longer give it. Called BEFORE the conceal rules are defined, because
-- both start on the name's first column and the later definition wins it: a
-- name with a symbol is drawn as the symbol, any other keeps the command
-- colour it had. The lookahead skips the Type, Import or Export that may
-- follow `Module`, as Coqtail's own start pattern does.
function M.module_name()
  if current_syntax() ~= "coq" then
    return
  end
  vim.cmd([[syntax match rocqModName "\%(\<\%(Module\%(\s\+\%(Type\|Import\|Export\)\)\?\|Section\|End\)\s\+\)\@<=\%(\%(Type\|Import\|Export\)\s\)\@!\k\+"]])
  vim.cmd([[highlight default link rocqModName coqVernacCmd]])
end

-- Rocq lets a class field be written `field :: T`, which declares it an
-- instance as well as a projection. Coqtail predates that form: its
-- coqRecField region ends on a single colon, so the first colon closes the
-- region as coqVernacPunctuation and the second falls through to the term
-- inside as coqTermPunctuation. One token, drawn in two different colours.
--
-- The two regions below are Coqtail's own, at syntax/coq.vim:385-386, with two
-- changes. The end pattern is widened to take both colons, ordered longest
-- first so a single colon parses exactly as it did. And the end carries
-- `matchgroup=NONE`, so that a conceal rule can reach those columns at all: a
-- region's end match accepts no contained items while a matchgroup is set on
-- it. The colon then takes the region's own colour instead of
-- coqVernacPunctuation, which is why coqRecField is linked to it.
--
-- The Info panel's syntax carries the same two regions word for word
-- (coq-infos.vim:122-123); the Goal panel's has no records at all, and
-- `syntax clear` on a group it has never defined fails with E28.
local function record_field()
  if not vim.tbl_contains({ "coq", "coq-infos" }, current_syntax()) or lexical() then
    return
  end
  vim.cmd([[syntax clear coqRecField]])
  vim.cmd([[syntax region coqRecField contained contains=coqField keepend matchgroup=coqVernacPunctuation start="{" matchgroup=NONE end="::\|:"]])
  vim.cmd([[syntax region coqRecField contained contains=coqField keepend matchgroup=coqVernacPunctuation start=";" matchgroup=NONE end="::\|:"]])
  vim.cmd([[highlight! link coqRecField coqVernacPunctuation]])
end

-- Coqtail matches its operators with one long alternation of single and
-- double characters (syntax/coq.vim:75). `-/>` is in none of its branches, so
-- the three characters were drawn as three runs, two colours split down the
-- middle. One match over the whole spelling replaces them; an after/syntax
-- file is sourced last, so it wins the column by definition order.
--
-- `Type` because this is a type-level operator: `a -/> b` is the proposition
-- that a does not imply b. The link is a `default` one, so naming the group
-- again elsewhere overrides it.
--
-- Called BEFORE the conceal rules, like module_name(): arrows.lua draws
-- `-/>` as the struck-out arrow from the same column, and the later
-- definition wins it. This match colours only the spellings the arrow's
-- guards refuse, such as `--/>`. It must not be contained in the conceal
-- rules either: with plain containedin=ALL it began INSIDE the arrow's first
-- piece, at the same column, ran on over `/>`, and the arrow's chain never
-- reached its second piece - the whole operator vanished.
function M.not_implies()
  vim.cmd(([[syntax match rocqNotImplies "-/>" containedin=ALLBUT,@%s]]):format(emit.CLUSTER))
  vim.cmd([[highlight default link rocqNotImplies Type]])
end

-- So that a module name can be drawn at all. Coqtail wraps a module in one
-- region and a section in another, and puts the name inside both matchgroups:
-- `Module Nat` is the start match and `End Nat.` the end match, and
-- matchgroup text accepts no contained items. It was worse than never:
-- Coqtail sets `syn sync minlines=50`, so in a long module the End line drew
-- the symbol or not depending on how the cursor had arrived.
--
-- The three regions below are Coqtail's own, at syntax/coq.vim:62-63 and 101,
-- with one change each: a \ze before the name, in the start and in the end.
-- The name is still required to follow and still captured by \z( ) for the
-- end to match against, but the match now stops before it, so the name is
-- ordinary text in every parse state. Its colour is kept by rocqModName and
-- rocqModDot instead. Only the source buffer: the Info panel's module region
-- is a different one, for printed modules.
local function modules()
  if not coqtail_source() then
    return
  end
  vim.cmd([[syntax clear coqModule coqSection]])
  vim.cmd([[syntax region coqModule contains=TOP matchgroup=coqVernacCmd fold start="\<Module\%(\_s\+\%(Type\|Import\|Export\)\)\?\_s\+\ze\z(\%(\%(Type\|Import\|Export\)\_s\)\@![[:digit:]']\@!\k\k*\)\%([^=]*\.\_s\)\@=" end="\<End\_s\+\ze\z1\_s*\.\_s"]])
  vim.cmd([[syntax region coqModule contains=TOP matchgroup=coqVernacCmd nextgroup=coqModVal start="\<Module\%(\_s\+\%(Type\|Import\|Export\)\)\?\_s\+\ze\z(\%(\%(Type\|Import\|Export\)\_s\)\@![[:digit:]']\@!\k\k*\)\%(.*:=\)\@=" end=":="me=e-2]])
  vim.cmd([[syntax region coqSection contains=TOP matchgroup=coqVernacCmd fold start="\<Section\_s\+\ze\z(\S\+\)\_s*\.\_s" end="\<End\_s\+\ze\z1\_s*\.\_s"]])
  vim.cmd([[syntax match rocqModDot "\%(\<\%(Section\|End\)\s\+\k\+\s*\)\@80<=\."]])
  vim.cmd([[highlight default link rocqModDot coqVernacCmd]])
end

-- A dot that belongs to a NOTATION rather than to the end of a sentence.
-- `Notation "'fun' x '.' y"` is legal and puts a spaced dot in the middle of a
-- term. Every Coqtail region ends on `\.\_s`, so the region closed there and
-- the rest of the term fell out to the top level as coqError.
--
-- The match keeps the region open by DELIBERATELY doing what keepend exists to
-- prevent: a contained item that starts before the region's end match
-- swallows it. That is why the pattern takes the space in front of the dot; a
-- dot-only pattern starts at the same column as the end match and loses to it
-- - measured, not assumed. Costs: a sentence whose final dot follows a space,
-- `Definition x := y .`, is not seen as ending, and prose reading
-- `word . word` is drawn as punctuation.
local function notation_dot()
  vim.cmd([[syntax match rocqNotationDot "\_s\.\_s" containedin=ALL]])
  vim.cmd([[highlight default link rocqNotationDot coqTermPunctuation]])
end

-- The match above cannot reach a region declared `keepend`, and Coqtail's
-- term-holding regions carry it together with a dot end. Those regions get
-- the guard in their end pattern instead: `\_s\@<!` in front of the dot.
--
-- Done by rewriting Coqtail's own lines rather than copying them: every
-- definition in that file is a single line, so each can be read, patched and
-- re-executed as it stands, where a copy would rot the next time Coqtail
-- changes. A group is cleared before it is re-added, and ALL of its
-- definitions are re-added - several groups are defined more than once, and
-- clearing takes every definition with it.
--
-- The Info panel's regions end on a blank line rather than a dot, and the
-- lexical syntax file has no region that ends on a dot, so neither needs this.
local DEFINITION = [[^syn\%[tax]\s\+\%(region\|match\|keyword\)\s\+\zs\k\+]]
local DOT_END = [[end="\.]]

-- Coqtail's syntax file, not this config's: the lexical syntax file sits in
-- syntax/ and would be read otherwise, quietly turning the patch into a no-op.
local function coqtail_syntax_file()
  local config = vim.fn.resolve(vim.fn.stdpath("config"))
  for _, path in ipairs(vim.fn.globpath(vim.o.runtimepath, "syntax/coq.vim", false, true)) do
    if vim.fn.resolve(path):sub(1, #config) ~= config then
      return path
    end
  end
end

local function sentence_ends()
  if not coqtail_source() then
    return
  end
  local path = coqtail_syntax_file()
  if not path then
    return
  end

  local definitions, patched = {}, {}
  for _, line in ipairs(vim.fn.readfile(path)) do
    local group = vim.fn.matchstr(line, DEFINITION)
    if group ~= "" then
      definitions[group] = definitions[group] or {}
      table.insert(definitions[group], line)
      if line:find("keepend", 1, true) and line:find(DOT_END, 1, true)
          and not vim.tbl_contains(patched, group) then
        table.insert(patched, group)
      end
    end
  end

  for _, group in ipairs(patched) do
    vim.cmd("syntax clear " .. group)
    for _, line in ipairs(definitions[group]) do
      vim.cmd(vim.fn.substitute(line, [[end="\\\.]], [[end="\\_s\\@<!\\.]], "g"))
    end
  end
end

-- After the conceal rules, in this order.
function M.corrections()
  record_field()
  modules()
  notation_dot()
  sentence_ends()
end

return M
