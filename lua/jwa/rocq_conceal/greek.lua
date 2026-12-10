-- The 24 Greek letter names in both cases, drawn as the letters.
--
-- Generated rather than listed so a codepoint can only be got wrong in one
-- place instead of forty-eight. Both blocks run in the order below, which
-- makes the codepoint the index - with one irregularity: U+03A2 is unassigned
-- and U+03C2 is FINAL sigma, so both blocks shift by one from index 17, and
-- they shift at the same index.
--
-- Each name is written with a backslash, `\alpha` and `\Alpha`; the bare
-- word is left as written, so `alpha` stays free as an ordinary identifier.
-- The trailing guard is pattern.post, so `\alpha'` keeps its prime and
-- `\alpha_conv` and `\alpha.b` stay as written.

local pattern = require("jwa.rocq_conceal.pattern")

local NAMES = {
  "alpha", "beta", "gamma", "delta", "epsilon", "zeta", "eta", "theta",
  "iota", "kappa", "lambda", "mu", "nu", "xi", "omicron", "pi",
  "rho", "sigma", "tau", "upsilon", "phi", "chi", "psi", "omega",
}

local CAPITAL_ALPHA = 0x0391
local SMALL_ALPHA = 0x03B1
local SHIFT_FROM = 17

local rows = {}
for index, name in ipairs(NAMES) do
  local offset = index - 1
  if offset >= SHIFT_FROM then
    offset = offset + 1
  end
  local capitalised = name:sub(1, 1):upper() .. name:sub(2)
  table.insert(rows, { pattern.backslash_identifier("\\" .. capitalised), CAPITAL_ALPHA + offset })
  table.insert(rows, { pattern.backslash_identifier("\\" .. name), SMALL_ALPHA + offset })
end

return rows
