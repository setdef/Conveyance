# How to move a C or C++ project's comments

This guide shows you how to move the Doxygen comments of a C or C++ project from its source files onto the declarations in its headers, so that the people who include a header have its whole contract.

You need:

- [Conveyance and Doxygen](install-conveyance.md#in-a-c-or-c-project)
- a declaration in a header for what your comments document
- a clean Git working tree, so that you can look at what changed and take it back

You don't have to build the project first, or say where its include folders are. The comments that are in a header already stay there, so a library that is only headers has nothing to move.

Conveyance leaves alone the files that your `Doxyfile` leaves out, as with `EXCLUDE`. If comments in other files should stay too, as in code that you copied from elsewhere or in examples, [leave those files alone](leave-files-alone.md#choose-what-to-list-in-a-c-or-c-project) first.

## 1. Write down what moves

In the project's root:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init doxygen
```
<!-- SPDX-SnippetEnd -->

It writes `.config/conveyance/config.kdl`. Commit that file, so that everybody's runs move the same comments.

If the message is that the folder isn't a project's root, it has none of [the files that Conveyance looks for](../reference/c-and-cpp.md#files) there, as in a project that Bazel or a shell script builds. Write `.config/conveyance/config.kdl` yourself, with this line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move { doxygen }
```
<!-- SPDX-SnippetEnd -->

## 2. Say what your macros stand for

If a macro with parentheses is part of your declarations, as in `TILL_API(int) till_pay(int amount);`, Doxygen takes `TILL_API` for the name of the function. Your `Doxyfile` has to say what the macro stands for:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
MACRO_EXPANSION = YES
PREDEFINED      = "TILL_API(x)=x"
```
<!-- SPDX-SnippetEnd -->

A `Doxyfile` with those two lines will do, in the project's root or in a folder such as `docs/`. Your pages need the same two settings to show such a function under its name.

A macro without parentheses, as in `TILL_API int till_pay(int amount);`, needs nothing, and neither does `__attribute__` or `__declspec`. One among the parameters that only the source file has, as in `void till_log(UNUSED int level)`, needs an entry too: `"UNUSED="`.

## 3. See what would move

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

If every line has an arrow, go on with the next step. If lines say what is wrong instead, each says what to do about it. Do that before you go on. [How to fix what stops a move](fix-what-stops-a-move.md) has more about each. Expect two kinds in a project that has never been tidied:

- **A function has a comment and no declaration in a header.** If only its own file uses it, make it `static`, and its comment stays. Otherwise, [declare it](fix-what-stops-a-move.md#has-no-declaration-declare-it-in-).
- **A function has a comment in both files,** often a short one in the header and a long one in the source file. Doxygen prints the two as one. [Put them together](fix-what-stops-a-move.md#has-a-different-comment-on-its-declaration) in one of the files.

If there are too many for one sitting, [move the comments in parts](move-in-parts.md).

If you expected more lines, look at the end of the output first. When your `Doxyfile` leaves out files with doc comments, a line there says how many. To have the comments in such a file move, take it out of `EXCLUDE`.

Then look for [comments that Conveyance passes over](../reference/c-and-cpp.md#comments-that-move) without a word:

- **Those with a command such as `\file` or `\fn`,** which [says what the comment is about](../reference/c-and-cpp.md#commands-that-keep-a-comment-in-place). A comment with `\fn` moves when [the function that it names is right below](../reference/c-and-cpp.md#commands-that-move-with-a-comment). If that function is there and the comment stays, the parameters may have changed since. Correct them behind `\fn`, and the comment moves.
- **Those above an `#include`.** They count as comments about the file. If one is about the function below, put it right above that function.
- **Those that start with a row of stars,** as in `/*****`. Doxygen passes over them too, unless your `Doxyfile` has `JAVADOC_BANNER = YES`.
- **Those in [files with other endings](../reference/c-and-cpp.md#files),** such as `.tpp` and `.inl`, where many C++ projects define their templates.

To see how one header will read, move its comments alone, look, and take it back:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move --only include/shop/till.h
git diff
git restore .
```
<!-- SPDX-SnippetEnd -->

## 4. Move the comments

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move
git diff
```
<!-- SPDX-SnippetEnd -->

If you want it all back, run `git restore .`.

Build the project, and run its tests and linters. Only comments have moved, but the headers have changed, so the compiler has to read every file that includes them again.

## 5. Check what people get

- **Your pages have to be built from the headers.** Look at `INPUT` in your `Doxyfile`. If it lists only the folder of the source files, add the one of the headers. If it lists only the headers, your pages now have the comments that they lacked.

  > [!WARNING]
  > When `INPUT` leaves out the headers, Doxygen builds pages without the comments that moved.

- **A header needs a comment with `\file` for its functions to be on its page.** Without one, Doxygen leaves out functions that are in no class or namespace, unless your `Doxyfile` has `EXTRACT_ALL = YES`. If you build your pages from the headers alone, add `/** \file */` to the top of each.

- **Compare a few pages** with the ones from before.
- **The headers that you install are the ones with the comments.** If a script takes the comments out of them, or writes one big header from many, look at what it makes.

## 6. Commit, and keep the comments there

Commit the move by itself, so that it is easy to review. Then have [your CI](check-in-ci.md) or [a Git hook](check-before-a-commit.md) run `conveyance check`, or the next comment will be in a source file again.
