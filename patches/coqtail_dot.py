#!/usr/bin/env python3
"""Re-apply the sentence-splitter patch to Coqtail after an install or update.

Coqtail cuts a .v file into sentences itself, textually, before sending
anything to Rocq, and its rule is that a '.' followed by a blank or by the
end of the line ends one (python/coqtail.py, _find_dot_after). A tree whose
lambda and quantifiers are written with a dot -- [fun x . body],
[forall x . p] -- therefore has every such statement cut at the notation:
Coqtail sends [Theorem t : forall (m : Nat) (n : Nat) .] on its own and Rocq
answers "Syntax error: [term level 200] expected after '.'". The file still
compiles; only stepping through it breaks.

A sentence terminator is always glued to the token in front of it (Qed.,
reflexivity.) while a notation's separator never is, so requiring the
character before the dot not to be whitespace separates the two exactly.
The cost is [Qed .], which is legal Coq that nobody writes.

A symbol of a notation may also end in a dot and be followed by a blank:
[x /. y], [x %. y], [x |. y], [x ^. y], [x &. y], [~. x]. Such a dot is
glued to '/', '%', '|', '^', '&' or '~', and no sentence of Rocq ends in one
of these six characters, so a dot behind one of them is not a terminator
either. Without this, [Definition q := (n /. d).] is sent as far as [/.] and
Rocq answers "Syntax error: [term] expected after '/.'". A new symbol that
ends in a dot behind another character has to be added to the list below.

The patch is then hidden from git with [update-index --assume-unchanged],
because lazy.nvim refuses to update a plugin whose [git ls-files -d -m] is
non-empty (lua/lazy/manage/task/git.lua): a plain edit here does not merely
risk being overwritten, it blocks every later :Lazy sync for this plugin.
With the bit set, git reports the file as clean, an update overwrites it
freely, and this script -- wired as the plugin's build step -- puts the
change back afterwards. The bit is cleared first so that the update git just
performed was an ordinary one.

That clearing only reaches the successful path, and the failing one locks
itself: with the bit set, a checkout that must rewrite this file may refuse
with [Entry 'python/coqtail.py' not uptodate. Cannot merge.] instead of
overwriting it. The update then fails, build never runs, the bit is never
cleared, and the next update fails the same way. Running this script by hand
breaks the loop, since clearing the bit is the first thing it does:

    python3 ~/.config/nvim/patches/coqtail_dot.py ~/.local/share/nvim/lazy/Coqtail

Or clear it directly, in the plugin directory:

    git update-index --no-assume-unchanged python/coqtail.py

Run it from the plugin directory, or give that directory as the first
argument. Doing nothing when the patch is already in place is deliberate:
lazy.nvim runs this on every update. Refusing loudly when the surrounding
code has changed is deliberate too -- a patch that silently stops applying
is worse than one that fails.
"""

import pathlib
import subprocess
import sys

ORIGINAL = '''        elif line[dot_pos : dot_pos + 2].rstrip() == b".":
            # Don't stop for '.' used in qualified name or for '..'
            return (sline, scol + dot_pos)
'''

# What an earlier version of this script wrote: the whitespace rule alone. It
# is replaced like the original, so that a plugin patched before gets the
# rule for the symbols as well.
PREVIOUS = '''        elif (
            line[dot_pos : dot_pos + 2].rstrip() == b"."
            and not lines[sline][scol + dot_pos - 1 : scol + dot_pos].isspace()
        ):
            # Don't stop for '.' used in qualified name or for '..', and do
            # not stop for a '.' with whitespace before it: a sentence
            # terminator is always glued to the token in front of it, while
            # the separator of a [fun x . body] or [forall x . p] notation
            # never is. Without this, such a sentence is cut at the notation
            # and Rocq answers "expected after '.'".
            return (sline, scol + dot_pos)
'''

PATCHED = '''        elif (
            line[dot_pos : dot_pos + 2].rstrip() == b"."
            and not lines[sline][scol + dot_pos - 1 : scol + dot_pos].isspace()
            and lines[sline][scol + dot_pos - 1 : scol + dot_pos]
            not in (b"/", b"%", b"|", b"^", b"&", b"~")
        ):
            # Don't stop for '.' used in qualified name or for '..', and do
            # not stop for a '.' with whitespace before it: a sentence
            # terminator is always glued to the token in front of it, while
            # the separator of a [fun x . body] or [forall x . p] notation
            # never is. Do not stop either for a '.' behind '/', '%', '|',
            # '^', '&' or '~': it ends the symbol of a notation such as
            # [x /. y], and no sentence ends in one of these characters.
            # Without this, such a sentence is cut at the notation and Rocq
            # answers "expected after '.'".
            return (sline, scol + dot_pos)
'''

RELATIVE = "python/coqtail.py"

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
target = root / RELATIVE

if not target.is_file():
    sys.exit("coqtail_dot: %s not found" % target)


def assume_unchanged(on):
    """Hide, or stop hiding, the patched file from [git ls-files -m]."""
    flag = "--assume-unchanged" if on else "--no-assume-unchanged"
    subprocess.run(
        ["git", "update-index", flag, RELATIVE],
        cwd=root,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )


assume_unchanged(False)

text = target.read_text()

if PATCHED not in text:
    found = [old for old in (ORIGINAL, PREVIOUS) if old in text]
    if not found:
        sys.exit(
            "coqtail_dot: _find_dot_after in %s is no longer the text this patch "
            "expects, so nothing was changed. Upstream has rewritten the sentence "
            "splitter; read it and update this script." % target
        )
    target.write_text(text.replace(found[0], PATCHED, 1))
    print("coqtail_dot: sentence splitter patched")

assume_unchanged(True)
