-- A binary literal in the fast-nat scope, `1010%nat_fast`, drawn as `0b1010`.
--
-- A conceal replaces characters where they stand and cannot insert any, so the
-- prefix cannot be put in front of the digits. Instead the whole literal is
-- SHIFTED two places to the right: the first source character is drawn as
-- `0`, the second as `b`, and every character after that - each later digit,
-- the `%`, and `nat_fast` as one piece - is drawn as the digit two places to
-- its left. Eleven characters of `10%nat_fast` become the four of `0b10`. The
-- digits vary, so no rule can know its glyph from its own spelling; it reads
-- it back, which is what the look-behinds below do, one rule per bit value.
--
-- Only the digits 0 and 1, because the scope holds binary literals and `0b`
-- would misreport any other digit. Only a literal: `(a + b)%nat_fast` has no
-- digits to shift and is left as written, and `%nat_fast_decimal` is a
-- different scope that the closing word boundary keeps out. Every glyph is
-- painted with Conceal, so the literal takes the ink rather than the number
-- colour.

-- How far a look-behind searches back, in bytes, for the start of the
-- literal. An unbounded one is tried from every earlier column, which is slow
-- on long lines; the bound has to exceed the longest literal written, or its
-- tail would be left half-shifted.
local REACH = 256
local BEHIND = [[\@]] .. REACH .. [[<=]]

-- The rest of the literal ahead of a digit, and ahead of the `%`.
local AHEAD = [=[\%([01]*%nat_fast\>\)\@=]=]
local WORD_AHEAD = [[\%(nat_fast\>\)\@=]]

-- The first digit of a literal, drawn as `0`.
local FIRST = [=[\<[01]]=] .. AHEAD

-- The second character, drawn as `b`: the second digit, or the `%` of a
-- one-digit literal.
local SECOND = [[\%(]]
  .. [=[[01]\%(\<[01][01]\)]=] .. BEHIND .. AHEAD
  .. [=[\|%\%(\<[01]%\)]=] .. BEHIND .. WORD_AHEAD
  .. [[\)]]

-- Every later character whose source two places to the left is `bit`.
local function shifted(bit)
  return [[\%(]]
    .. [=[[01]\%(\<[01]*]=] .. bit .. [=[[01][01]\)]=] .. BEHIND .. AHEAD
    .. [=[\|%\%(\<[01]*]=] .. bit .. [=[[01]%\)]=] .. BEHIND .. WORD_AHEAD
    .. [=[\|nat_fast\>\%(\<[01]*]=] .. bit .. [[%nat_fast\)]] .. BEHIND
    .. [[\)]]
end

return {
  { FIRST, string.byte("0") },
  { SECOND, string.byte("b") },
  { shifted("0"), string.byte("0") },
  { shifted("1"), string.byte("1") },
}
