# About the copy that Doxygen reads

Conveyance asks Doxygen what each comment in a C or C++ project documents. Doxygen never sees the project itself, though. Conveyance makes a copy of the code, changes it, and has Doxygen read that. This page is about why, and about what follows from it: why comments move that your pages have never shown, why others stay because of your `Doxyfile`, and why a macro in your code can stop a move.

## Why Doxygen

C++ is hard to read for a program. `Till::pay` in `till.cpp` may be one of four overloads in `till.hpp`, inside a namespace that another file opens, with a parameter whose type is spelled in another way. Somebody has to decide which declaration goes with which definition.

A compiler could. But it reads the code as it is built on one computer, so it needs every library that the project includes. And a compiler doesn't know what a comment documents. Doxygen's rules decide that for your readers, on the pages that they open and in the habits of the people who write the comments. So its answer is the one that counts, also where another reading would be possible.

There are exceptions, where nobody means what Doxygen says. It takes a comment at the top of a file, above the `#include` lines, for the documentation of the first function below them. And it takes `TEST(Till, Pays)` for a function called `TEST`, which would need a declaration like any other. Conveyance [leaves both comments where they are](../reference/c-and-cpp.md#comments-that-move). When a comment is on a `static_assert`, which has no entry on any page, Doxygen puts it on the next function. Conveyance [asks you](../how-to/fix-what-stops-a-move.md#is-code-that-doxygen-documents-nothing-with) instead.

## Why a copy

**Your project has more than one shape.** Take this file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#ifdef _WIN32
/** Opens the till's drawer through the Windows printer. */
int till_open_windows(const char *printer) { return 0; }
#else
/** Opens the till's drawer through a device file. */
int till_open_posix(const char *device) { return 0; }
#endif
```
<!-- SPDX-SnippetEnd -->

On any one computer, half of it doesn't exist. Doxygen reads one half too, and goes by the macros that your `Doxyfile` defines, not by the computer that it is on. So your pages may never have shown `till_open_windows`. If Conveyance went by that, the comment on it would stay in the source file for good, and `conveyance check` would pass. So the copy has the code of every branch, one below the other, and the comments in all of them move.

That works when each branch is whole. When one says `long`, the other says `int`, and the name of the function is below both, the two together aren't a declaration any more. The copy has only the first then, and a comment in the second is on nothing that Doxygen sees. You can tell what it is about, so Conveyance [stops and leaves that to you](../how-to/fix-what-stops-a-move.md#is-in-a-branch-of-an-if-that-is-another-way-to-write-part-of-a-declaration).

**A comment can have orders for Doxygen.** `\include` has it read a file, and a `Doxyfile` can list programs for it to run, such as a filter for each source file. That is fine for your project on your computer. It isn't for a branch that a stranger sent, which you check before you have read it. In the copy, a mark stands in place of each comment. The only commands left are those that say which code the comment is about, such as `\fn`, since Doxygen has to say whether that is the code below. Of your `Doxyfile`, Conveyance passes on only [the few settings that say how to read code](../reference/c-and-cpp.md#the-projects-doxyfile).

**Doxygen doesn't say where a comment is.** It says what the text of a function's documentation is, and not which lines it came from. With marks, the answer is plain: the function whose documentation has mark 12 is the one that comment 12 is about.

The price is time, since Doxygen has to read all of that, and a folder that appears in your project during a run and goes when it ends. On a Mac with Apple silicon, checking [muParser](https://github.com/beltoforion/muparser), with 28 files, takes about a second, and [lwIP](https://github.com/lwip-tcpip/lwip), with 482, takes about ten.

## Why some files aren't in it

Many projects have code in them that isn't theirs, such as a copy of SQLite. Few people who run Conveyance there expect a change in it, and many have already told Doxygen that it isn't theirs to document, with `EXCLUDE` in the `Doxyfile`. So Conveyance leaves those files alone, and nobody has to list them twice.

`INPUT` looks like the same thing from the other side, and it isn't. Many projects list only their headers there, or their headers and some examples, because the pages are about those. That doesn't make the source files somebody else's. The comments in them are just the ones that the pages lack. If Conveyance went by `INPUT`, they would stay in the source files, and the check would pass. So comments move that are in none of the files that your pages are built from, and only what somebody has excluded stays.

Some `Doxyfile`s are templates, with paths such as `@CMAKE_SOURCE_DIR@/lib` that a build fills in. Conveyance can't know those, so they leave nothing out. A message about a file that isn't yours is easy to act on. A comment that stayed because of a wrong guess at a path is hard to notice.

The reference has [the exact rules](../reference/c-and-cpp.md#files-that-the-doxyfile-leaves-out).

## Why a macro can stop a move

Many C libraries declare their functions through a macro:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
TILL_API(int) till_pay(struct till *till, long amount);
```
<!-- SPDX-SnippetEnd -->

To the compiler, `TILL_API(int)` becomes `int`, with something about a DLL around it. To somebody who hasn't seen the macro, this is a function called `TILL_API`, with a strange end. Doxygen thinks so too, on your pages as well as in a move.

Conveyance could look for the `#define` and work it out. But there are often three, for three compilers, and with every branch in the copy, none of them is the right one. You know what the macro means to a reader. You may have told Doxygen already, in `PREDEFINED`, if your pages look right. When you haven't, Conveyance stops, and asks you to. Guessing here would mean guessing at the name of a function in your public interface.

## Where Doxygen and the language disagree

Doxygen doesn't know everything that a compiler does. `string` below a `using namespace std;` and `std::string` are one type to a compiler and two words to Doxygen, so it may take a function and its declaration for strangers. Your pages have the same gap: the function is there twice, once with its documentation and once without.

Conveyance doesn't look past that. It says that the header has the name and that Doxygen doesn't take it for the same thing, and you spell the types alike. The move works then, and so does the page.
