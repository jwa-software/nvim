-- ============================================================================
-- rocq-dark: a Rocq window as the customised dracula-soft draws it, on the
-- terminal's deep violet. Every colour the window is drawn with in this
-- theme.
--
-- The values were read from the editor as it stood - dracula-soft with the
-- overrides in lua/jwa/colors.lua, each Rocq group resolved through the link
-- the syntax files give it - and are written down here so that they stay put
-- when the colourscheme changes. The page is the background colors.lua
-- paints, which is kitty's own; a change to that one is not followed here.
--
-- One departure from what dracula drew: the ink. It is the classic Dracula
-- foreground rather than dracula-soft's, and the syntax roles that are ink
-- in rocq-light - term keywords, tactics, constructors, strings, the
-- concealed symbols - are ink here as well, so a line like `intro h` reads
-- in one colour. Colour is left for the same few roles as in rocq-light.
--
-- Same shape as light.lua, entry for entry; see there for what each role is.
-- ============================================================================

return {
    page = {
        paper = "#241f38",
        ink = "#f8f8f2",
    },

    syntax = {
        comment = "#a8a8a8",
        number = "#fdc38e",
        vernacular = "#e8eda2",
        declared_name = "#a7dfef",
        proof_delimiter = "#a7dfef",
        todo = "#baa0e8",
        not_implies = "#a7dfef",
        term_keyword = "#f8f8f2",
        tactic = "#f8f8f2",
        constructor = "#f8f8f2",
        string = "#f8f8f2",
        conceal = "#f8f8f2",
    },

    margin = {
        indent_guide = "#505066",
        line_number = "#70747f",
        current_line_number = "#f6f6f5",
        end_of_buffer = "#292a35",
        wrap_marker = "#505066",
        special_key = "#3b4048",
        folded_line = "#70747f",
        window_separator = "#1c1c1c",
    },

    cursor = {
        line = "#7c7f8a",
        column = "#1c1c1c",
        selection = "#3e4452",
        matching_bracket = "#f6f6f5",
    },

    search = {
        match_text = "#1c1c1c",
        match_background = "#fdc38e",
        current_text = "#07080d",
        current_background = "#fce094",
        typing_text = "#fdc38e",
        typing_background = "#70747f",
        quickfix_text = "#1c1c1c",
        quickfix_background = "#e8eda2",
    },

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

    git = {
        added = "#97eda2",
        changed = "#a7dfef",
        removed = "#e1837f",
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

    styles = {
        current_line_number = { bold = true },
        -- Underlined only, as dracula draws it.
        matching_bracket = { underline = true },
        proof_delimiter = { underline = true },
        todo = { bold = true },
        misspelled = { underline = true },
        diagnostic_underline = { undercurl = true },
        underlined = { underline = true },
    },
}
