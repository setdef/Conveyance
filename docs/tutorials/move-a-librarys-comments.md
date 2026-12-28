# Move a C library's comments

In this tutorial, we take a C library of three functions whose comments are in its source file and whose declarations are in its header, and bring the two together. Along the way, we read a message from Conveyance and act on it, look at what a move changes, and see how a check catches the next comment that lands in the code.

It takes about 15 minutes. You need [Git](https://git-scm.com/), an editor, and a terminal. If you know what a function and a header are, you know enough C. You don't need a compiler. If you write C++, follow along: every step is the same there.

## Install Conveyance and Doxygen

[Doxygen](https://www.doxygen.nl/) builds documentation from comments in C and C++. Conveyance asks it what each comment is about, so we need both. Make a folder for the lesson, and go there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir lesson
cd lesson
```
<!-- SPDX-SnippetEnd -->

Then take the steps for your system.

**On a Mac,** with [Homebrew](https://brew.sh/):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
brew install doxygen
curl --location --remote-name https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-arm64-darwin.tar.gz
tar -xzf Conveyance-arm64-darwin.tar.gz
export PATH="$PWD/Conveyance-arm64-darwin:$PATH"
```
<!-- SPDX-SnippetEnd -->

**On Debian or Ubuntu:**

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
sudo apt install doxygen curl
curl --location --remote-name https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-x86_64-linux.tar.gz
tar -xzf Conveyance-x86_64-linux.tar.gz
export PATH="$PWD/Conveyance-x86_64-linux:$PATH"
```
<!-- SPDX-SnippetEnd -->

On another Linux, the package is called `doxygen` too, and the other three lines are the same.

**On Windows,** in PowerShell:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
curl.exe --location --remote-name https://github.com/doxygen/doxygen/releases/download/Release_1_18_0/doxygen-1.18.0.windows.x64.bin.zip
curl.exe --location --remote-name https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-x64-mingw-ucrt.zip
mkdir doxygen
tar -xf doxygen-1.18.0.windows.x64.bin.zip -C doxygen
tar -xf Conveyance-x64-mingw-ucrt.zip
$env:PATH = "$PWD\doxygen;$PWD\Conveyance-x64-mingw-ucrt;$env:PATH"
```
<!-- SPDX-SnippetEnd -->

Let's check that both commands are there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
doxygen --version
conveyance --version
```
<!-- SPDX-SnippetEnd -->

The first prints 1.9.1 or a later version. The second prints the version of Conveyance, and the Ruby inside it. You don't need a Ruby. If your terminal can't find one of them, you may have opened another window since: the line with `PATH` is for this window alone.

## Make a library to practice on

We are going to work on a till, the drawer that a shop keeps its money in. Make a folder for it, with a folder for the headers and one for the code:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir till
cd till
mkdir include
mkdir src
git init --quiet
```
<!-- SPDX-SnippetEnd -->

First, the header, which people include when they use the library. Save this as `include/till.h`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#ifndef TILL_H
#define TILL_H

/** A till that takes payments in cents. */
struct till {
    long total; /**< The money in the till, in cents. */
};

void till_open(struct till *till, long cash);

int till_pay(struct till *till, long amount);

#endif
```
<!-- SPDX-SnippetEnd -->

Next, the code. Save this as `src/till.c`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#include "till.h"

/** Opens a till with @p cash cents in it. */
void till_open(struct till *till, long cash)
{
    till->total = cash;
}

/** Whether a payment of @p amount puts money in. */
static int is_payment(long amount)
{
    return amount > 0;
}

/**
 * Adds @p amount cents to the till.
 *
 * @return 0, or -1 when @p amount isn't positive.
 */
int till_pay(struct till *till, long amount)
{
    if (!is_payment(amount)) return -1;

    /* Nothing is added when the line above returns. */
    till->total += amount;
    return 0;
}

/** Takes all the money out, and returns how much it was. */
long till_empty(struct till *till)
{
    long total = till->total;

    till->total = 0;
    return total;
}
```
<!-- SPDX-SnippetEnd -->

Last, a file that builds the library. Save this as `CMakeLists.txt`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```cmake
cmake_minimum_required(VERSION 3.20)
project(till C)
add_library(till src/till.c)
target_include_directories(till PUBLIC include)
```
<!-- SPDX-SnippetEnd -->

We won't build anything here. Conveyance takes this file as the sign of a project's root.

Commit all three, so that we can see later what changed:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit --quiet --message "Add a till"
```
<!-- SPDX-SnippetEnd -->

Now look at `till_pay` in each file. It returns an `int`. What does the `int` mean? The header doesn't say, and the header is what people get when they install a library. The comment that says it is in `src/till.c`, which they may never see.

## Say what moves

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init doxygen
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: wrote .config/conveyance/config.kdl:
move { doxygen }
```
<!-- SPDX-SnippetEnd -->

Conveyance has written down in a [settings file](../reference/settings.md) that the comments that Doxygen reads move in this project, so we don't have to say it again.

## See what would move

`conveyance check` looks at the project and never changes your code, so you can run it as often as you like:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

While it works, it says what it is doing, such as `conveyance: reading the project`. We leave those lines out on this page. Then it prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
src/till.c:29: till_empty has no declaration. Declare it in include/till.h.
conveyance: changed no file: 1 of 3 doc comments can't move, and this version moves the others only once it can
```
<!-- SPDX-SnippetEnd -->

This isn't a mistake of yours. We left something out on purpose, and Conveyance found it. Read the first line from left to right: where the comment is, what it is about, what is wrong, and what to do. There are three doc comments to move, and two have a declaration to go to. The third is on `till_empty`, which we never declared.

Notice that Conveyance doesn't offer to move the other two. In this version, they wait until the third can move too. ([Why?](../explanation/whole-moves.md#why-one-comment-holds-up-the-others))

So let's declare `till_empty`. Change `include/till.h` to this, with one function more at the end:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#ifndef TILL_H
#define TILL_H

/** A till that takes payments in cents. */
struct till {
    long total; /**< The money in the till, in cents. */
};

void till_open(struct till *till, long cash);

int till_pay(struct till *till, long amount);

long till_empty(struct till *till);

#endif
```
<!-- SPDX-SnippetEnd -->

And check again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
src/till.c:3: till_open -> include/till.h:9
src/till.c:15: till_pay -> include/till.h:11
src/till.c:29: till_empty -> include/till.h:13
conveyance: 3 doc comments would move
```
<!-- SPDX-SnippetEnd -->

Now each comment has a line, with an arrow from where it is to where it would go.

## Move the comments

Before you run the next command, count the comments in `src/till.c` that start with `/**`. There are four, and three would move. Which one stays, and why?

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
src/till.c:3: till_open -> include/till.h:9
src/till.c:15: till_pay -> include/till.h:11
src/till.c:29: till_empty -> include/till.h:13
conveyance: moved 3 doc comments
```
<!-- SPDX-SnippetEnd -->

Open `src/till.c`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#include "till.h"

void till_open(struct till *till, long cash)
{
    till->total = cash;
}

/** Whether a payment of @p amount puts money in. */
static int is_payment(long amount)
{
    return amount > 0;
}

int till_pay(struct till *till, long amount)
{
    if (!is_payment(amount)) return -1;

    /* Nothing is added when the line above returns. */
    till->total += amount;
    return 0;
}

long till_empty(struct till *till)
{
    long total = till->total;

    till->total = 0;
    return total;
}
```
<!-- SPDX-SnippetEnd -->

The comment on `is_payment` is left. That function is `static`, so no other file can call it. What it does isn't part of the contract, and its comment stays with the code. So does the one inside `till_pay`, which is for somebody who changes that function.

Now open `include/till.h`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#ifndef TILL_H
#define TILL_H

/** A till that takes payments in cents. */
struct till {
    long total; /**< The money in the till, in cents. */
};

/** Opens a till with @p cash cents in it. */
void till_open(struct till *till, long cash);

/**
 * Adds @p amount cents to the till.
 *
 * @return 0, or -1 when @p amount isn't positive.
 */
int till_pay(struct till *till, long amount);

/** Takes all the money out, and returns how much it was. */
long till_empty(struct till *till);

#endif
```
<!-- SPDX-SnippetEnd -->

This file is the contract now: what you give, what you get, and what the `int` means. Whoever has the header has your words.

Run the move once more, to see what happens when there is nothing to do:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: every doc comment is on its declaration
```
<!-- SPDX-SnippetEnd -->

Running it again is always safe.

Commit the move:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit --quiet --message "Move the doc comments into the header"
```
<!-- SPDX-SnippetEnd -->

## Catch the next one

Habits are strong. Sooner or later, somebody writes a comment above a function in a `.c` file again. Let's be that somebody, and add a function at the end of `src/till.c`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#include "till.h"

void till_open(struct till *till, long cash)
{
    till->total = cash;
}

/** Whether a payment of @p amount puts money in. */
static int is_payment(long amount)
{
    return amount > 0;
}

int till_pay(struct till *till, long amount)
{
    if (!is_payment(amount)) return -1;

    /* Nothing is added when the line above returns. */
    till->total += amount;
    return 0;
}

long till_empty(struct till *till)
{
    long total = till->total;

    till->total = 0;
    return total;
}

/** Returns 1 when there is no money in the till, and 0 otherwise. */
int till_is_empty(const struct till *till)
{
    return till->total == 0;
}
```
<!-- SPDX-SnippetEnd -->

Declare it in `include/till.h`, on a line after `long till_empty(struct till *till);`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
int till_is_empty(const struct till *till);
```
<!-- SPDX-SnippetEnd -->

And run the check:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
src/till.c:31: till_is_empty -> include/till.h:21
conveyance: 1 doc comment would move
```
<!-- SPDX-SnippetEnd -->

`conveyance check` also ends with an exit status of 1, which programs take for a failure. That is all that a CI job or a Git hook needs to stop a commit like this one.

You know what to do about it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
src/till.c:31: till_is_empty -> include/till.h:21
conveyance: moved 1 doc comment
```
<!-- SPDX-SnippetEnd -->

## What you have done

You have a library whose contract is in its header, and a check that keeps it there. You read a message, found what was missing, and fixed it, which is most of the work in a bigger project too.

To do the same in a project of your own, go on with [How to move a C or C++ project's comments](../how-to/move-c-and-cpp-comments.md). If a step here didn't work, or you got stuck, ask on [the forum](https://forum.setdef.com/c/conveyance).
