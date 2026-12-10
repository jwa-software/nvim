-- Reserved words drawn as symbols, defined as :syntax keyword items.
--
-- Keywords, so they outrank Coqtail's. Safe as bare words because each is
-- RESERVED: none can be a module name, so none appears in a qualified name
-- the way an ordinary identifier can. A keyword is also the only shape that
-- works here - Coqtail declares these with :syn keyword too, and nothing but
-- another keyword can take a column from one.
--
-- `forsome` is the existential, written to match `forall`. `exists` is NOT
-- here: it is an ordinary English word as well as Rocq's quantifier, and a
-- comment saying "no such proof exists" came out with a symbol in the middle
-- of the sentence. `forsome` is the spelling that wants the symbol, and
-- `\exists` in latex.lua the LaTeX one. The same trap took `contains`, `All`
-- and `Any`, which were dropped outright.

return {
  { "forall", 0x2200 },
  { "forsome", 0x2203 },
  { "fun", 0x03BB },
}
