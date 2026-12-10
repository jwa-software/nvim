-- ============================================================================
-- The typewriter palette: every colour the scheme uses, named for what it
-- paints. A shade is tuned here and nowhere else in the scheme.
--
-- The page is nearly monochrome on purpose. Almost everything is drawn in
-- the one ink, and colour is spent on a few things only: a keyword, the name
-- being declared, a number, a comment.
--
-- Rocq windows are not painted from this table. The Rocq themes
-- (lua/jwa/rocq_theme/) have palettes of their own, tuned separately, and a
-- shade changed here does not reach them - nor is it meant to.
-- ============================================================================

return {
    paper = "#ebe6d5",
    ink = "#5882a6",
    comment = "#9c9c9c",
    number = "#ba8a5f",
    -- Every keyword, and preprocessor lines.
    keyword = "#959e18",
    -- A name at the place it is defined, not where it is used.
    declared_name = "#12b5e3",
    -- The ink at 20% over the paper: enough to line an indent up by, and
    -- well behind the code. Deliberately NOT the comment grey - a guide that
    -- shares a colour with comments reads as text in the margin.
    indent_guide = "#ced2cc",
    -- What a language server writes between the tokens: types, parameter
    -- names. A blue-grey a step fainter than comments, so a hint cannot be
    -- mistaken for something that is in the file.
    inlay_hint = "#b3b7c4",
    -- A line a language server writes ABOVE a definition, such as its
    -- inferred type. Meant to be read, unlike a hint, so it is nearly as
    -- strong as the ink - and green-leaning, so that a line which is not in
    -- the file is not taken for one that is.
    code_lens = "#3a9188",
    -- The paper, darkened: a tenth for a selection, which has to be seen at
    -- a glance, and a twenty-fifth for the cursor line, which only has to be
    -- findable. Both keep the ink readable on top of them.
    selection = "#d4cfc0",
    cursor_line = "#e2ddcc",
}
