-- Turns rows of the conceal tables into Vim syntax items.
--
-- Two shapes of row:
--
--   match    { pattern, codepoint }  a :syntax match
--   set      see Emitter:set below   a chain of matches, one glyph each
--
-- An emitter numbers the items it creates, so one is made per buffer and the
-- names come out the same every time the syntax is loaded.

local pattern = require("jwa.rocq_conceal.pattern")

local M = {}

-- Coqtail's -/> colour correction is defined before these items. Referring
-- to a cluster lets that correction exclude each arrow piece as it is added.
M.CLUSTER = "rocqConceals"

local Emitter = {}
Emitter.__index = Emitter

-- `containment` is the containedin= option every top-level item carries; see
-- init.lua for why it is what it is.
function M.new(containment)
  return setmetatable({ containment = containment, items = 0, sets = 0 }, Emitter)
end

-- 'cchar' takes exactly one character, but any character: a space included,
-- which is how the arrows draw a gap. A plain U+0020
-- survives as the value of `cchar=` at the end of the command, which was
-- checked rather than assumed, since whitespace ends every other argument on
-- that line.
local function cchar(codepoint)
  return vim.fn.nr2char(codepoint)
end

-- A piece of a set drawn as nothing at all: concealed without a cchar, which
-- under the window's conceallevel 2 takes no cell.
M.HIDDEN = false

-- The conceal options of one piece: its replacement character, or none.
local function conceal_char(codepoint)
  if codepoint == M.HIDDEN then
    return ""
  end
  return " cchar=" .. cchar(codepoint)
end

local function join_cluster(name)
  vim.cmd(("syntax cluster %s add=%s"):format(M.CLUSTER, name))
end

function Emitter:next_item_name()
  self.items = self.items + 1
  local name = "rocqConcealed" .. self.items
  join_cluster(name)
  return name
end

function Emitter:match(row)
  local pat, codepoint = row[1], row[2]
  vim.cmd(('syntax match %s "%s" conceal %s cchar=%s'):format(
    self:next_item_name(), pat, self.containment, cchar(codepoint)))
end

-- Only the prefix can start this chain. It checks for a decimal exponent
-- followed by }[ so ordinary digits and braces keep their own syntax.
function Emitter:fixed_list()
  local superscripts = { 0x2070, 0x00B9, 0x00B2, 0x00B3, 0x2074, 0x2075, 0x2076, 0x2077, 0x2078, 0x2079 }
  join_cluster("rocqFixedList,rocqFixedListDigit,rocqFixedListEnd")
  vim.cmd([[syntax match rocqFixedListEnd /}/ contained conceal]])
  for index, codepoint in ipairs(superscripts) do
    vim.cmd(("syntax match rocqFixedListDigit /%d/ contained conceal cchar=%s nextgroup=rocqFixedListDigit,rocqFixedListEnd")
      :format(index - 1, cchar(codepoint)))
  end
  vim.cmd(([[syntax match rocqFixedList /\\List\.Fixed\^{\ze[0-9]\+}\[/ %s conceal cchar=%s nextgroup=rocqFixedListDigit]])
    :format(self.containment, cchar(0x2112)))
end

-- A word drawn as several glyphs. 'cchar' takes one, so the word is cut into
-- as many adjacent pieces as there are glyphs and each piece gets its own
-- rule. The glyphs appear in the order the PIECES do, not in any order the
-- word implies, so where the cut falls is arbitrary.
--
--   pieces     the word cut into pieces, each a Vim pattern
--   codes      one codepoint per piece
--   backslash  the word begins with a backslash and takes no leading guard:
--              the usual one is a word start, and a word cannot start on a
--              backslash, so with it in place the rule would never fire
--   trailing   replaces the trailing guard after the LAST piece; the default
--              is pattern.setpost. The operators among the arrows bring their
--              own, possibly none (the empty string).
--
-- Pieces chain with contained + nextgroup. The two obvious alternatives fail:
-- \zs moves where a match is reported but not where the engine starts trying
-- it, so a second rule still has to begin at a column the first already
-- consumed and never fires at all; a lookbehind is correct but drops Vim onto
-- its backtracking engine and is then attempted at every column of every line,
-- which doubled the buffer's whole syntax cost.
--
-- Emitted back to front so every nextgroup target exists before it is named,
-- and numbered per set so two sets sharing a piece spelling - "al" ends both
-- PRational and PReal - cannot chain into each other's tail. Piece one
-- carries both guards and, through \ze, requires the rest of the word to
-- follow, which is what leaves the later pieces nothing to re-check.
function Emitter:set(set)
  self.sets = self.sets + 1
  local pieces, codes = set.pieces, set.codes
  local trailing = set.trailing
  if trailing == nil then
    trailing = pattern.setpost
  end

  for i = #pieces, 1, -1 do
    local pat, options
    if i == 1 then
      pat = (set.backslash and "" or pattern.pre) .. pieces[1]
      options = self.containment
    else
      pat = pieces[i]
      options = "contained"
    end

    local after = table.concat(pieces, "", i + 1)
    if after ~= "" then
      pat = pat .. [[\ze]] .. after
      options = options .. (" nextgroup=rocqNumSet%d_%d"):format(self.sets, i)
    end
    if i == 1 then
      pat = pat .. trailing
    end

    local name = ("rocqNumSet%d_%d"):format(self.sets, i - 1)
    join_cluster(name)
    vim.cmd(('syntax match %s "%s" conceal %s%s'):format(
      name, pat, options, conceal_char(codes[i])))
  end
end

return M
