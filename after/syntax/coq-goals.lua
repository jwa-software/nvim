-- The Goal panel draws the same symbols as the source buffer. Coqtail's panel
-- syntaxes are files of their own, so the rules have to be brought in here.
-- Called directly rather than through :runtime, which would also pull in
-- Coqtail's syntax/coq.vim - the whole source-file grammar - on top of the
-- panel's own. Window options are set by lua/jwa/rocq_panels.lua.
require("jwa.rocq_conceal").apply()
