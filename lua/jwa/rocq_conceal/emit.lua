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

function Emitter:indexed_tau()
  join_cluster("rocqIndexedTau,rocqTauDigit,rocqTauComma,rocqTauEnd")
  vim.cmd([[syntax match rocqTauEnd /}/ contained conceal]])
  vim.cmd([[syntax match rocqTauComma /,\s*/ contained conceal cchar=, nextgroup=rocqTauDigit]])
  for digit = 0, 9 do
    vim.cmd(([[syntax match rocqTauDigit /%d/ contained conceal cchar=%s nextgroup=rocqTauDigit,rocqTauComma,rocqTauEnd]])
      :format(digit, cchar(0x2080 + digit)))
  end
  -- Check both indices and the closing brace before concealing the prefix.
  vim.cmd(([[syntax match rocqIndexedTau /\C\\tau_{\ze[0-9]\+,\s*[0-9]\+}/ %s conceal cchar=%s nextgroup=rocqTauDigit]])
    :format(self.containment, cchar(0x03C4)))
end

-- Validate the whole length before starting the chain. An unsupported
-- letter (X, Y or Z) must keep the entire argument readable in its source form.
function Emitter:fixed_list()
  local superscripts = {
    ["0"] = 0x2070, ["1"] = 0x00B9, ["2"] = 0x00B2, ["3"] = 0x00B3, ["4"] = 0x2074,
    ["5"] = 0x2075, ["6"] = 0x2076, ["7"] = 0x2077, ["8"] = 0x2078, ["9"] = 0x2079,
    a = 0x1D43, b = 0x1D47, c = 0x1D9C, d = 0x1D48, e = 0x1D49, f = 0x1DA0,
    g = 0x1D4D, h = 0x02B0, i = 0x2071, j = 0x02B2, k = 0x1D4F, l = 0x02E1,
    m = 0x1D50, n = 0x207F, o = 0x1D52, p = 0x1D56, q = 0x107A5, r = 0x02B3,
    s = 0x02E2, t = 0x1D57, u = 0x1D58, v = 0x1D5B, w = 0x02B7, x = 0x02E3,
    y = 0x02B8, z = 0x1DBB,
    A = 0x1D2C, B = 0x1D2E, C = 0xA7F2, D = 0x1D30, E = 0x1D31, F = 0xA7F3,
    G = 0x1D33, H = 0x1D34, I = 0x1D35, J = 0x1D36, K = 0x1D37, L = 0x1D38,
    M = 0x1D39, N = 0x1D3A, O = 0x1D3C, P = 0x1D3E, Q = 0xA7F4, R = 0x1D3F,
    S = 0xA7F1, T = 0x1D40, U = 0x1D41, V = 0x2C7D, W = 0x1D42,
  }
  local chars = vim.tbl_keys(superscripts)
  table.sort(chars)
  join_cluster("rocqFixedList,rocqFixedListChar,rocqFixedListSep")
  -- The comma supplies the opening element bracket. Its closing bracket
  -- is already present in the source, including for nested lists.
  vim.cmd([[syntax match rocqFixedListSep /\s*,\s*/ contained conceal cchar=[]])
  for _, char in ipairs(chars) do
    vim.cmd(([[syntax match rocqFixedListChar /\C%s/ contained conceal cchar=%s nextgroup=rocqFixedListChar,rocqFixedListSep]])
      :format(char, cchar(superscripts[char])))
  end
  vim.cmd(([[syntax match rocqFixedList /\C\\List\.Fixed\[\s*\ze[%s]\+\s*,/ %s conceal cchar=%s nextgroup=rocqFixedListChar]])
    :format(table.concat(chars), self.containment, cchar(0x2112)))
end

-- A word drawn as several glyphs. 'cchar' takes one, so the word is cut into
-- as many adjacent pieces as there are glyphs and each piece gets its own
-- rule. The glyphs appear in the order the PIECES do, not in any order the
-- word implies, so where the cut falls is arbitrary.
--
--   pieces     the word cut into pieces, each a Vim pattern
--   codes      one codepoint per piece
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
    local pat = pieces[i]
    local options = i == 1 and self.containment or "contained"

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
