# What a run prints

`conveyance move` and `conveyance check` print each move on standard output, one to a line. Everything else goes to standard error.

## Moves

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
lib/shop/till.rb:12: Shop::Till#pay -> sig/shop/till.rbs:9
```
<!-- SPDX-SnippetEnd -->

A line has the place of the comment, the name of what it documents, and the place of its declaration. The line numbers are those from before the move, and count from 1. The lines are sorted by the place of the comment.

A comment that documents two things has a line for each, and counts once in the summary.

| Command | Lists |
| - | - |
| `conveyance move` | The moves that it made, after it made them |
| `conveyance move --quiet` | Nothing |
| `conveyance move --dry-run`, with `--quiet` or without | The moves that it would make |
| `conveyance check`, with `--quiet` or without | The moves that `conveyance move` would make |

When there is a problem, this version doesn't list any move, unless it [had already written some files](../explanation/whole-moves.md#what-happens-when-a-run-is-cut-short). A minor release [can list more](command.md#when-a-comment-cant-move).

## Problems

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
lib/shop/till.rb:30: Shop::Till#empty has no declaration. Declare it in sig/shop/till.rbs.
```
<!-- SPDX-SnippetEnd -->

A problem in a file starts with the place, or with the file alone when it is about the whole file. It says what is wrong, and then [what to do](../how-to/fix-what-stops-a-move.md). A run lists all that it finds, not only the first, also with `--quiet`. A minor release [can shorten that list](command.md#when-a-comment-cant-move) for `move --quiet`. What keeps a run from starting, such as a mistake on the command line or a word that the settings file can't have, is one line that starts with `conveyance:`.

## Files that a `Doxyfile` leaves out

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: 3 files with doc comments stay as they are, since they're left out in docs/Doxyfile
```
<!-- SPDX-SnippetEnd -->

A run about `doxygen` comments says how many source files and headers with a doc comment [the project's `Doxyfile` leaves out](c-and-cpp.md#files-that-the-doxyfile-leaves-out). The line is in front of the summary, whatever the summary says. With `--only`, it counts the files among those that `--only` names. `--quiet` leaves it out. It doesn't change the exit status.

## Summaries

The last line sums up the run. `--quiet` leaves it out.

| Summary | [Status](command.md#exit-status) |
| - | - |
| `conveyance: moved 4 doc comments` | 0 |
| `conveyance: every doc comment is on its declaration` | 0 |
| `conveyance: no other doc comment has to move`, after a line about [files that a `Doxyfile` leaves out](#files-that-a-doxyfile-leaves-out) | 0 |
| `conveyance: 4 doc comments would move`, after `move --dry-run` | 0 |
| `conveyance: 4 doc comments would move`, after `check` | 1 |
| `conveyance: changed no file: 1 of 4 doc comments can't move, and this version moves the others only once it can` | 2 |
| `conveyance: changed no file: 1 problem, and this version moves doc comments only once every problem is solved` | 2 |
| `conveyance: stopped with 2 doc comments moved. Running the same command again finishes the move` | 2 |

With `--only`, the second reads `every doc comment that --only names is on its declaration`, and the third `no other doc comment that --only names has to move`.

## Hidden text

When Ruby comments with text between `#--` and `#++` move, a line says where [people find that text afterwards](../explanation/markdown-and-as-written.md#text-that-was-hidden). `--quiet` keeps this line.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: the source of RDoc's pages has the text between #-- and #++ of 1 doc comment, once it is in a signature file, and ri prints it
```
<!-- SPDX-SnippetEnd -->

After a move as written, the line is:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: RDoc's pages show the text between #-- and #++ of 1 doc comment, once it is in a signature file
```
<!-- SPDX-SnippetEnd -->

## Progress

On a terminal, a run says what it is doing, on standard error: `conveyance: reading the project`, `conveyance: working out the moves`, and `conveyance: writing the files`. `--quiet` leaves these out, and so does a standard error that isn't a terminal.

## Paths and characters

- **Paths start from the current folder,** also with `--project`, so that an editor or a terminal can open them. They have a `/` between folders on every system.
- **A control character in a name is an escape,** such as `\n` or `\e`, so a line of the output is always one item.
- **The output is UTF-8.**
