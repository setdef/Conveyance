# How to move a large project's comments in parts

This guide shows you how to move the comments of a big project over several commits, when one move would be too much to review or too many messages stand in its way.

In this version, a comment that can't move [holds up every other one](../reference/command.md#when-a-comment-cant-move) in the run. [`--only`](../reference/command.md#--only) makes the run about some files, and the messages about all others don't stop it.

## Before you start

Write the settings file, so that every part moves in the same way:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init
```
<!-- SPDX-SnippetEnd -->

Then count what is ahead of you. The last line says how many comments can't move:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

If the messages are about files that Conveyance can't read, correct those first, or [leave the files alone](leave-files-alone.md) in the settings. A file that it can't read stops every run, `--only` or not.

## Move one part

1. Pick a folder or a file, of code or of signatures:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   conveyance check --only lib/shop/money
   ```
   <!-- SPDX-SnippetEnd -->

   A comment is in the run when its own file is there, or the file of its declaration. So `--only sig/shop/money.rbs` works too. In a C or C++ project, naming a header is often the shortest way, as in `--only include/shop/money.h`.

2. [Act on the messages.](fix-what-stops-a-move.md) They are about this part alone.

3. Move it, look at it, and commit it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   conveyance move --only lib/shop/money
   git diff
   git commit --all --message "Move the doc comments of Shop::Money"
   ```
   <!-- SPDX-SnippetEnd -->

Repeat with the next folder until `conveyance check` lists nothing.

## Keep the parts that are done

Until every part has moved, `conveyance check` fails for the whole project. Check the parts that are done instead, and add to the list as you go:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check --only lib/shop/money lib/shop/tax.rb
```
<!-- SPDX-SnippetEnd -->

When all of them have moved, take `--only` out.

If a part of the project will keep its comments in the code for good, [list it with `leave`](leave-files-alone.md) in the settings instead.
