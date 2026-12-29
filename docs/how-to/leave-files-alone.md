# How to leave files alone

This guide shows you how to keep Conveyance away from files whose comments shouldn't move, such as code that you copied from another project, or signature files that a tool writes again.

## List the files

Add [`leave`](../reference/settings.md#leave) to `.config/conveyance/config.kdl`, on a line of its own, outside the braces of `move`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move { rdoc as=markdown }
leave "lib/shop/vendor" "sig/generated"
```
<!-- SPDX-SnippetEnd -->

Write all files and folders after one `leave`. Each path starts from the project's root and is a name, not a pattern: `"lib/*_pb.rb"` is a file with a star in its name. To cover many files, list the folder that they are in.

A path may lead to nothing. So you can list a folder that is only there after a tool has run.

## Know what it covers

| What you list | What happens |
| - | - |
| Code | Its comments stay where they are. |
| A signature file | No comment goes onto a declaration in it. A comment that only this file declares stays in the code, without a message. |
| A JavaScript file or its declaration file | Neither changes, since the two are read together. |
| A C or C++ header | No comment goes into it. A comment on what only this header declares stays in the source file, without a message. |

`conveyance check` says nothing about any of these, so it can pass while the comments of a vendored folder are in its code.

## Choose what to list in a C or C++ project

Conveyance already leaves alone what your `Doxyfile` leaves out, such as a folder under `EXCLUDE`. Run `conveyance check` to see whether there is any:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: 3 files with doc comments stay as they are, since they're left out in Doxyfile
```
<!-- SPDX-SnippetEnd -->

Look for others that should stay. Many C and C++ projects have libraries of other people in folders such as `third_party` or `extern`, and Conveyance moves the comments there too when nothing leaves them out. If there are doc comments in your example programs, their folder counts as well. No header declares the functions of an example, so each comment on one would stop the move.

If your pages can do without those files, add them to `EXCLUDE` in the `Doxyfile`. Doxygen and Conveyance both pass over them then:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
EXCLUDE = third_party src/sqlite3.c examples
```
<!-- SPDX-SnippetEnd -->

If you want them on your pages, or have no `Doxyfile`, list them after `leave`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move { doxygen }
leave "third_party" "src/sqlite3.c" "examples"
```
<!-- SPDX-SnippetEnd -->

If a file under `EXCLUDE` or `EXCLUDE_PATTERNS` isn't left alone, look up [how Conveyance reads the two](../reference/c-and-cpp.md#files-that-the-doxyfile-leaves-out). A pattern such as `vendor/*` fits nothing, for example, and `*/vendor/*` does.

You don't have to list Git submodules, the packages that npm, vcpkg, or Bundler installed, or the folders that CMake, Ninja, and Meson build in. [Conveyance passes over those](../reference/c-and-cpp.md#files).

## Choose what to list for generated signatures

If a tool writes `sig/generated` from your code, as rbs-inline does, and other signatures are written by hand, list `sig/generated`. The comments on what it declares then stay in the code, where the tool reads them, and the rest move.

If a tool writes signatures for things that you don't document, such as the methods that Rails makes for a model, you can leave the setting out. There is no comment that could go there.

## Look at the result

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

The files that you listed aren't in what it prints. If one is, compare its path with the one in the settings, capitals included.
