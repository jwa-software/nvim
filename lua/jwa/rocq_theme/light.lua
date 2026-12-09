-- ============================================================================
-- rocq-light: blue ink on cream paper. Every colour a Rocq window is drawn
-- with in this theme.
--
-- The two Rocq themes share their rules (groups.lua) and differ only in
-- these tables; dark.lua has the same shape, entry for entry. Each entry is
-- named for the ROLE it plays, and each role has its own entry even where
-- two share a value - here most of the syntax roles are the one ink - so
-- that one can be tuned without moving the other. No colour is written
-- anywhere else in the theme.
--
-- The theme is complete on purpose. `page` and `syntax` are the look that
-- was designed for Rocq; the rest are values a Rocq window used to borrow
-- from the active colourscheme - line numbers, the selection, the search
-- highlight - written down so that the window depends on no colourscheme.
-- ============================================================================

return {
    -- The sheet and the one ink almost everything is written in.
    page = {
        paper = "#ebe6d5",
        ink = "#5882a6",
    },

    syntax = {
        comment = "#9c9c9c",
        number = "#ba8a5f",
        -- The words that open a sentence: Definition, Lemma, Require.
        vernacular = "#959e18",
        -- The name a sentence declares.
        declared_name = "#12b5e3",
        -- `Proof` and the word that closes it.
        proof_delimiter = "#0c1112",
        -- The TODO inside a comment.
        todo = "#baa0e8",
        -- The `-/>` operator.
        not_implies = "#a7dfef",
        -- Term-level keywords and punctuation: forall, fun, match, `:`.
        term_keyword = "#5882a6",
        -- Tactics, and the punctuation inside a proof.
        tactic = "#5882a6",
        -- A constructor, where an Inductive or a match names it.
        constructor = "#5882a6",
        string = "#5882a6",
        -- Every symbol a conceal rule draws.
        conceal = "#5882a6",
    },

    -- What stands beside or behind the text.
    margin = {
        -- The ink at 20% over the paper: enough to line an indent up by,
        -- and well behind the code.
        indent_guide = "#ced2cc",
        line_number = "#70747f",
        current_line_number = "#000000",
        -- The `~` on the lines past the end of the buffer.
        end_of_buffer = "#292a35",
        -- The markers for a wrapped or truncated line.
        wrap_marker = "#505066",
        -- Unprintable characters shown as text.
        special_key = "#3b4048",
        folded_line = "#70747f",
        window_separator = "#1c1c1c",
    },

    cursor = {
        line = "#7c7f8a",
        column = "#1c1c1c",
        selection = "#3e4452",
        matching_bracket = "#000000",
    },

    search = {
        match_text = "#1c1c1c",
        match_background = "#fdc38e",
        -- The match under the cursor.
        current_text = "#07080d",
        current_background = "#fce094",
        -- The match shown while the pattern is still being typed.
        typing_text = "#fdc38e",
        typing_background = "#70747f",
        quickfix_text = "#1c1c1c",
        quickfix_background = "#e8eda2",
    },

    -- How far the proof assistant has got, drawn by Coqtail over the source.
    proof = {
        checked = "#000087",
        sent = "#5f5f87",
        error = "#e1837f",
    },

    diff = {
        added_text = "#292a35",
        added_background = "#87e58e",
        changed = "#fdc38e",
        removed = "#dd6e6b",
        changed_text = "#70747f",
    },

    -- The signs git puts in the margin.
    git = {
        added = "#2e7d32",
        changed = "#a7dfef",
        removed = "#e1837f",
        -- A whole changed line, when that view is switched on: the text, and
        -- the background behind it for each kind of change. The backgrounds
        -- are entries of their own rather than the sign colours, because a
        -- colour that reads as a mark on the paper is too dark to put text
        -- on.
        line_text = "#1c1c1c",
        line_added = "#97eda2",
        line_changed = "#a7dfef",
        line_removed = "#e1837f",
        staged_added = "#597b60",
        staged_changed = "#467c7b",
        staged_removed = "#7f605c",
        blame = "#f6f6f5",
    },

    diagnostic = {
        error = "#dd6e6b",
        warning = "#e8eda2",
        info = "#a7dfef",
        hint = "#a7dfef",
    },

    spelling = {
        misspelled = "#e1837f",
        doubtful = "#e8eda2",
    },

    -- The standard syntax groups. Rocq's own groups cover everything the
    -- Rocq syntax draws, so nothing reaches these today; they are here so
    -- that a group which one day links to `Type` or `Keyword` still finds a
    -- colour that belongs to this theme rather than to the editor's.
    standard = {
        sky = "#a7dfef",
        straw = "#e8eda2",
        lilac = "#baa0e8",
        rose = "#e48cc1",
        mint = "#87e58e",
        apricot = "#fdc38e",
        coral = "#e1837f",
        ash = "#a8a8a8",
        slate = "#70747f",
        silver = "#e0e2ea",
    },

    -- The attributes, by role, of the groups that carry any. A theme may
    -- weight a role differently from the other one, so they are data here
    -- rather than fixed in the rules.
    styles = {
        current_line_number = { bold = true },
        -- Bold as well as underlined: the bracket is one character among
        -- ink of nearly the same weight, and has to be found at a glance.
        matching_bracket = { bold = true, underline = true },
        proof_delimiter = { underline = true },
        todo = { bold = true },
        misspelled = { underline = true },
        diagnostic_underline = { undercurl = true },
        underlined = { underline = true },
    },
}
