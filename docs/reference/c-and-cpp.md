# Doxygen comments

`doxygen` comments move from a project's C and C++ source files onto the declarations in its headers. Doxygen says what a comment documents, and which declaration goes with a definition.

## Files

| Files | Endings, in lowercase or uppercase |
| - | - |
| Source files | `.c`, `.cc`, `.cpp`, `.cxx`, and `.c++` |
| Headers | `.h`, `.hh`, `.hpp`, `.hxx`, and `.h++` |

Conveyance reads them everywhere below the project's root, except in:

- files and folders whose names start with a dot
- a folder that a build wrote, which has `CMakeCache.txt`, `build.ninja`, or `meson-private` in it
- a folder with a `.git` in it, such as a submodule
- folders of installed packages: `node_modules`, `vcpkg_installed`, and `vendor/bundle`
- a folder of vcpkg's, which has `.vcpkg-root` in it
- an unpacked app of Conveyance's

Files that [the project's `Doxyfile` leaves out](#files-that-the-doxyfile-leaves-out) stay as they are, like those under [`leave`](settings.md#leave).

A folder is a project's root when it has `.config/conveyance/config.kdl`, `Doxyfile`, `CMakeLists.txt`, `meson.build`, `configure.ac`, or `Makefile` in it.

> [!WARNING]
> Files with other endings are passed over, such as `.inl`, `.ipp`, and `.tpp`, and no message says so. Their comments stay, and `conveyance check` passes.

## Comments that move

A comment starts with `/**`, `/*!`, `///`, or `//!`. Lines of `///` or `//!` right below one another are one comment. A comment that starts with a row of stars counts too, when the project's `Doxyfile` has `JAVADOC_BANNER = YES`. A row that Doxygen reads as part of a comment moves with it: `/**********//**` at its start, or a line of slashes above and below lines of `///`. A comment moves when Doxygen takes it for the documentation of one of these:

| In the source file | The name in messages |
| - | - |
| A function | `till_pay` |
| A function in a namespace | `shop::open` |
| A method, constructor, or destructor that is defined outside of its class, Qt's slots included | `shop::Till::pay`, `shop::Till::Till`, or `shop::Till::~Till` |
| An operator | `shop::operator==` or `shop::Till::operator bool` |
| A variable, or a static member of a class | `till_count` or `shop::Till::opened` |
| A namespace | `shop` |

A template is one like any other, and each overload is a separate one.

A comment always moves as it is written, and takes the indentation of its declaration. The comments in every branch of an `#if` move, except those below `#if 0` or `#if false`. Where the branches are several ways to write part of one declaration, such as its type, Conveyance [reads the first alone](../explanation/the-copy-that-doxygen-reads.md#why-a-copy).

These comments stay in the source file, and Conveyance doesn't mention them:

- a comment on what only its file can use: a `static` function or variable, `main`, what is in an unnamed namespace, and a type, a macro, or a member of a class that the file itself defines
- a comment on an `inline` function, or in C++ on a constant, that no header declares
- a comment on a function that several branches of an `#if` start in different ways, when the first makes it `static`, or when the comment is in a later one and each ends inside the parentheses of the parameters
- a comment inside a function, or on a value of an array
- a comment above a `;` by itself, or above the `}` of a block
- a comment that says itself what it is about, with `\file`, `\defgroup`, `\class`, or [another such command](#commands-that-keep-a-comment-in-place)
- a comment with `\fn` or [one of four other commands](#commands-that-move-with-a-comment), when that isn't about the code right below
- a comment above an `#include`, since it is about the file
- a row of slashes with a title, such as `//////////// Payments ////////////`
- a comment on a unit test: on a macro of GoogleTest, Catch2, doctest, Boost.Test, Check, CppUTest, or Unity, or on one that has `TEST` or `SCENARIO` as a word of its name, such as `SHOP_TEST(pays)`. In a file that includes `unity.h`, that is also a `void` function whose name starts with `test`, `spec`, or `should`, unless a header declares it. Other functions in a test file are like those in any file.
- a comment between `\cond` and `\endcond`, unless `ENABLED_SECTIONS` in the `Doxyfile` has the section
- a license or copyright notice with a blank line or a directive below it
- a comment that has only a directive for a tool, such as `/// NOLINTNEXTLINE`
- a comment that starts with `/*` or `//`

## The declaration that a comment goes onto

When several headers declare the name, Conveyance looks in this order:

1. The header with the same name as the source file, such as `till.h` for `till.c`. Among several of that name, it is the one that shares the most folders with the source file.
2. The only other header that declares it.

When neither settles it, [the move stops](../how-to/fix-what-stops-a-move.md#is-declared-at--and--keep-one-of-them). In one header, the first declaration counts, also when it is in a branch of an `#if`.

The comment on a namespace goes onto the line that opens it, in the header with the same name as the source file, or in the only one that opens it.

The comment goes above the whole declaration: above `template <class T>`, an attribute such as `[[nodiscard]]`, and a comment for the next line such as `// NOLINTNEXTLINE`. A comment behind the code, such as `///< In cents.`, goes behind the declaration.

When the declaration has the same comment already, the comment only leaves the source file. These [stop the move](../how-to/fix-what-stops-a-move.md#c-and-c-projects):

- no header declares the name, and other files could use it
- the declaration has a different comment
- a header has the name, and Doxygen doesn't take it for the same thing, as when the types of the parameters differ, or when a macro such as `UNUSED` is in one of the two alone
- other code starts the line of the declaration
- the comment is on a parameter
- the comment is on the call of a macro that isn't a unit test, or on code that Doxygen documents nothing with: a `static_assert`, an `extern "C" {`, another name for a namespace, or an `import`
- the comment is below the call of a macro without a semicolon, and what follows could be part of the call
- a macro with parentheses is in front of the function, and `PREDEFINED` doesn't have it
- the comment is in a branch of an `#if` that writes part of a declaration in another way than the first
- the comment is on a namespace that several headers open, and none of them has the name of the source file
- the comment has a license notice or a directive for a tool besides the documentation
- a comment with `\fn` has the parameters of a class template in the name, as in `\fn T Drawer<T>::take(T a)`, since Doxygen doesn't take that for the method inside of the class

## Commands that keep a comment in place

A comment with one of these says itself what it is about, so the code below it doesn't count. A `\` or an `@` can start them:

`\addtogroup`, `\category`, `\class`, `\concept`, `\def`, `\defgroup`, `\dir`, `\enum`, `\example`, `\file`, `\idlexcept`, `\interface`, `\mainpage`, `\module`, `\name`, `\package`, `\page`, `\protocol`, `\struct`, `\subpage`, `\typedef`, `\union`, `\weakgroup`, `\{`, and `\}`

An alias in the `Doxyfile` counts as what it stands for.

### Commands that move with a comment

A comment with `\fn`, `\var`, `\property`, `\namespace`, or `\overload` with a function behind it moves when Doxygen takes the command for the thing right below the comment. It moves as it is written, with the command, and what stops any other comment stops it too. When the command is about something else, the comment stays, and Conveyance doesn't mention it.

These are examples of a comment above `int pay(int amount)`:

| The comment has | What happens |
| - | - |
| `\fn int pay(int amount)`, `\fn int pay(int a)`, or `\fn pay(int)` | It moves. The names of the parameters don't matter. |
| `\fn int refund(int amount)` | It stays, since it is about another function. |
| `\fn int pay(long amount)` | It stays, since the types of the parameters differ. |
| `\fn pay` | It stays. Doxygen takes a name alone only for a function without parameters, or for the one method of that name in its class, as in `\fn Till::pay`. |
| `\fn int pay(int amount)`, and a second command that says what the comment is about | It stays. |
| An alias for `\fn` | It stays. |

With overloads, the comment goes onto the declaration of the one that it names. A comment with one of these commands also stays above an `#include`, among the parameters, and behind the code.

In a header, such a comment right above the declaration that it names is the comment on that declaration.

## The project's `Doxyfile`

A `Doxyfile` is optional. Conveyance takes the one nearest to the root, by any of the names that people give it, such as `Doxyfile`, `docs/Doxyfile.in`, `api.Doxyfile`, or `doxygen.cfg`. These settings count:

| Setting | What it changes |
| - | - |
| `PREDEFINED`, when `MACRO_EXPANSION` is `YES` | What a macro in a declaration stands for |
| `ALIASES` | Which comments have a command that keeps them in place |
| `JAVADOC_BANNER` | Whether a comment that starts with a row of stars is a doc comment |
| `ENABLED_SECTIONS` | Which sections between `\cond` and `\endcond` are documented |
| `CPP_CLI_SUPPORT` and `TYPEDEF_HIDES_STRUCT` | How Doxygen reads the code |
| `EXCLUDE`, `EXCLUDE_PATTERNS`, and `CASE_SENSE_NAMES` | [Which files stay as they are](#files-that-the-doxyfile-leaves-out) |

No other setting counts. Conveyance doesn't follow `@INCLUDE`, and leaves out a value in `PREDEFINED` or `ENABLED_SECTIONS` that has a `\`, an `@`, a quote, a comment, or a variable such as `$(HOME)` in it.

`__attribute__`, `__declspec`, and `__extension__` don't need an entry in `PREDEFINED`.

### Files that the `Doxyfile` leaves out

`EXCLUDE` and `EXCLUDE_PATTERNS` leave out the source files and headers that they list or fit, and everything in such a folder. The comments in these files stay, and no comment goes onto a declaration in them. A comment on what only such a header declares stays in the source file, without a message. A run says [how many files with doc comments](output.md#files-that-a-doxyfile-leaves-out) are left out.

`INPUT`, `RECURSIVE`, and `FILE_PATTERNS` leave nothing out. With `INPUT = include`, the comments in `src` move all the same, and with `INPUT = src`, the headers in `include` take them. A file in a folder under `EXCLUDE` is left out also when `INPUT` lists it.

Conveyance reads the two settings like this:

- **A path** in `EXCLUDE` starts from the folder of the `Doxyfile` or from the project's root: from the one where more of the paths in `INPUT` and `EXCLUDE` lead to something. When both have as many, a file is left out only when it is left out from both.
- **A pattern** in `EXCLUDE_PATTERNS` has to fit the name of a file or folder, or its whole path from the root of the disk. `vendor` and `*/vendor/*` leave out what is in a folder `vendor`, and `vendor/*` leaves out nothing.
- **Capitals** count on every system. With `CASE_SENSE_NAMES = NO`, they don't count in `EXCLUDE_PATTERNS`.
- **A value that a build fills in** leaves nothing out. That is any value with a `$`, `@`, `%`, `{`, `}`, `\`, or `[!` in it, such as `@CMAKE_SOURCE_DIR@/lib`. A setting with a line such as `@INCLUDE` below it leaves nothing out either.

## Doxygen

Conveyance runs the `doxygen` that is first in your `PATH`, in [one of the versions that it can use](compatibility.md#c-and-c-projects). It gives Doxygen a copy of the project's files, with a mark in place of each comment, in a folder in the project whose name starts with `.conveyance`. The folder is gone when the run ends. If somebody kills the run, the folder can stay, and you can delete it. ([Why a copy?](../explanation/the-copy-that-doxygen-reads.md))

## What Conveyance doesn't do in C and C++ projects

- It doesn't add a declaration that is missing, or change one.
- It doesn't move a comment out of a header.
- It doesn't move a comment on a parameter, and stops there.
- It doesn't read Objective-C.
- It doesn't compare the text of your pages, only [which comment is on which entry](../explanation/whole-moves.md#how-it-checks-that-nothing-was-lost).
- It doesn't run the project's code, a compiler, or a program that is in the `Doxyfile`, such as an `INPUT_FILTER`.
