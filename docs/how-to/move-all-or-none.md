# How to move all of a project's comments or none

This guide shows you how to have a script move a project's comments only when all of them can move. When one can't, what `conveyance move` does with the others [can differ between versions](../reference/command.md#when-a-comment-cant-move). This way works in every 1.x release.

## Check first, then move

Save this as a script, such as `bin/move-comments`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
#!/bin/sh
status=0
conveyance check || status=$?
[ "$status" -le 1 ] || exit "$status"
conveyance move
```
<!-- SPDX-SnippetEnd -->

`conveyance check` exits with 2 when a comment can't move. The script then ends with that status and the messages of the check, and nothing has changed. A status of 1 is no reason to stop here: it means that there are comments to move, and that each of them can.

So don't join the two commands with `&&`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
# Wrong: this never moves a comment.
conveyance check && conveyance move
```
<!-- SPDX-SnippetEnd -->

There, `conveyance move` runs only after a check that found nothing to move.

If you name a kind or use `--only`, write the same words after both commands. The check is about the same comments as the move then.

## Finish a move that was cut short

A move writes several files, and something can stop it in between, such as Ctrl-C. Some comments are on their declarations then, and none is lost. Run the script again, and it [moves the rest](../explanation/whole-moves.md#what-happens-when-a-run-is-cut-short).
