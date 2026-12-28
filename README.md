# Conveyance

Put your docs where your types are, and keep them there.

[![Release](https://img.shields.io/github/v/release/setdef/Conveyance?sort=semver&color=a2c93e)](https://github.com/setdef/Conveyance/releases/latest) [![npm](https://img.shields.io/npm/v/@setdef/conveyance?label=npm&color=a2c93e)](https://www.npmjs.com/package/@setdef/conveyance) [![Gem](https://img.shields.io/gem/v/conveyance?label=gem&color=a2c93e)](https://rubygems.org/gems/conveyance) [![CI](https://img.shields.io/github/actions/workflow/status/setdef/Conveyance/ci.yml?branch=trunk&label=CI)](https://github.com/setdef/Conveyance/actions/workflows/ci.yml?query=branch%3Atrunk) [![Downloads](https://img.shields.io/github/downloads/setdef/Conveyance/total?color=a2c93e)](https://github.com/setdef/Conveyance/releases) [![License: MIT](https://img.shields.io/badge/license-MIT-a2c93e)](#license)  
[![Platforms: macOS, Linux, Windows](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux%20%7C%20Windows-a2c93e)](#compatibility) [![Docs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fconveyance.setdef.com%2Fdocs%2Fllms.txt&search=v%5Cd%2B%5C.%5Cd%2B%5C.%5Cd%2B&label=docs&color=1d4ed8&logo=readthedocs&logoColor=white)](https://conveyance.setdef.com/) [![For agents: llms.txt](https://img.shields.io/badge/for%20agents-llms.txt-6d28d9?logo=markdown&logoColor=white)](https://conveyance.setdef.com/docs/llms.txt)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/conveyance/19/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/conveyance/19/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/conveyance/19/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

Your function's signature says that `percent` is a number. It also can't be more than 50, and you say so in a comment above the code. The people who call the function never see that comment. When they use your JavaScript package, their editor reads its `.d.ts` file. When they install your C or C++ library, they get its headers. A Ruby project with [RBS](https://github.com/ruby/rbs) signatures has the same split: types in `sig/`, docs in `lib/`.

With one command, Conveyance moves every doc comment in your code onto the signature it documents: your RBS, your `.d.ts` files, or your headers. Your users then find the whole contract in one file: what to give, what comes back, and what can go wrong. Your code keeps the comments that are about the code. When a comment has nowhere to go, Conveyance says which one and what to do about it. No comment gets lost.

It is for Ruby developers who write RBS, in gems and in Rails applications, for JavaScript developers who write `.d.ts` files, and for C and C++ developers who write [Doxygen](https://www.doxygen.nl/) comments.

## How Conveyance compares

- **Show your docs in your users' editors.** With the comments in your `.js`, `.c`, or `.cpp` files, people who point at your function see its types and none of your words. With Conveyance, they see both.
- **Ship your docs with your library.** Doxygen puts the comments of your `.c` files on your pages, and people who open the header you ship find a bare list of functions. With Conveyance, your docs are in the header, and on your pages as before.
- **Know that nothing got lost.** Cut and paste a comment onto the wrong declaration, and nothing tells you. Conveyance compares your documentation before and after the move, and changes your files only when every entry still has its comment.
- **Move once, and stay there.** Tidy up by hand, and the next doc comment lands in the code again. With `conveyance check` in CI or a commit hook, that commit fails until the comment is on its signature. On a Mac with Apple silicon, checking Conveyance itself, with more than 350 Ruby files, takes about a second, and so does checking [muParser](https://github.com/beltoforion/muparser), with 28 C++ files.
- **Maintain one copy.** With [`rbs annotate`](https://github.com/ruby/rbs), each comment is in your code and again in your signatures, and the second goes stale when you edit the first. With Conveyance, each comment is in one place.
- **Keep your words, line for line.** `rbs annotate` refills your paragraphs, and runs [YARD](https://yardoc.org/)'s `@param` tags together on one line. With Conveyance, every line stays a line.
- **Keep types out of your code.** With [rbs-inline](https://github.com/soutaro/rbs-inline) and [Sord](https://github.com/AaronC81/sord), your types are comments in your Ruby files, and a parameter without one becomes `untyped`. With Conveyance, your types stay in `sig/`, and your docs join them.
- **Keep the types you wrote.** Run [`tsc --declaration`](https://www.typescriptlang.org/docs/handbook/declaration-files/dts-from-js.html) on a `.js` file that has no types in its comments, and it writes `percent: any` over the `percent: number` in your `.d.ts` file. Conveyance never changes a type.
- **Keep the headers you wrote.** With [makeheaders](https://www.hwaci.com/sw/mkhdr/makeheaders.html), your headers are generated from your code, and your docs aren't in them. With Conveyance, your headers stay as you wrote them, and get your docs.
- **Move a whole project, not one function.** [Qt Creator](https://doc.qt.io/qtcreator/creator-reference-cpp-quick-fixes.html) has a quick fix that moves the comment of a function to its declaration. With Conveyance, one command moves every comment you have.
- **Nothing to build first.** Run Conveyance on a fresh clone of your C or C++ project. It doesn't need your compiler, your libraries, or your include paths, and it moves the comments below `#ifdef _WIN32` on a Mac, too.
- **Ruby, JavaScript, C, and C++, in one run.** `rbs annotate`, rbs-inline, and Sord are for Ruby, `tsc` is for JavaScript, and makeheaders is for C and C++. Conveyance moves the comments of all four.
- **No Ruby on your computer? Fine.** `npm install` or an archive brings Conveyance with the Ruby that it runs on, already compiled.

## Example

Here is the same function in Ruby, JavaScript, and C. To see a whole project after the move, open [Conveyance's signatures](https://github.com/setdef/Conveyance/tree/trunk/sig/conveyance).

### Ruby

This is a Ruby module with one method, in `lib/price.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
module Price
  # Takes +percent+ off +cents+, and rounds down. Raises ArgumentError
  # when +percent+ is more than 50.
  def self.discount(cents, percent)
    raise ArgumentError, "at most 50 percent" if percent > 50

    # Multiply first, since dividing drops what is after the point.
    cents * (100 - percent) / 100
  end
end
```
<!-- SPDX-SnippetEnd -->

Its signature is in `sig/price.rbs`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
module Price
  def self.discount: (Integer cents, Integer percent) -> Integer
end
```
<!-- SPDX-SnippetEnd -->

Move the comment:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move rdoc --as=markdown
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
lib/price.rb:2: Price.discount -> sig/price.rbs:2
conveyance: moved 1 doc comment
```
<!-- SPDX-SnippetEnd -->

Now `sig/price.rbs` has the whole contract:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
module Price
  # Takes `percent` off `cents`, and rounds down. Raises ArgumentError
  # when `percent` is more than 50.
  def self.discount: (Integer cents, Integer percent) -> Integer
end
```
<!-- SPDX-SnippetEnd -->

The comment inside the method is still in `lib/price.rb`, beside the code it is about.

`rdoc` stands for the comments that [RDoc](https://github.com/ruby/rdoc) and [YARD](https://yardoc.org/) read above Ruby code. Does RDoc build your pages? It reads Markdown in signature files, so `--as=markdown` turned `+percent+` into `` `percent` ``. Does YARD? Then `--as=written` moves every character as it is.

### JavaScript

In a JavaScript package, run `conveyance move jsdoc`. This is `price.d.ts` after it, and what an editor shows to everybody who calls `discount`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ts
/**
 * Takes `percent` off `cents`, and rounds down.
 *
 * @throws {RangeError} When `percent` is more than 50.
 */
export function discount(cents: number, percent: number): number
```
<!-- SPDX-SnippetEnd -->

### C and C++

In a C library, `price.h` declares `long discount(long cents, int percent);`, and the comment is in `price.c`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#include "price.h"

/**
 * Takes @p percent off @p cents, and rounds down.
 *
 * @return The price, or -1 when @p percent is more than 50.
 */
long discount(long cents, int percent)
{
    if (percent > 50) return -1;

    /* Multiply first, since dividing drops what is after the point. */
    return cents * (100 - percent) / 100;
}
```
<!-- SPDX-SnippetEnd -->

Move it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move doxygen
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
price.c:3: discount -> price.h:1
conveyance: moved 1 doc comment
```
<!-- SPDX-SnippetEnd -->

Now `price.h`, which your users include, says what the `long` means:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
/**
 * Takes @p percent off @p cents, and rounds down.
 *
 * @return The price, or -1 when @p percent is more than 50.
 */
long discount(long cents, int percent);
```
<!-- SPDX-SnippetEnd -->

In C++, the comments on methods, constructors, operators, and templates go into the header too, and each overload gets the comment that is about it.

## Compatibility

Conveyance includes the Ruby that it runs on, so you don't need to install one. It has builds for:

| System | Processor | Versions |
| - | - | - |
| macOS | Apple silicon | macOS 26 or later |
| Linux | x86-64 | glibc 2.28 or later, or musl 1.2.5 or later |
| Windows | x86-64 | Windows 11, or Windows Server 2025 |

There is no build for a Mac with an Intel processor, or for Linux or Windows on ARM.

It works with:

| In your project | Versions |
| - | - |
| Ruby | Code up to the syntax of Ruby 4.1, and signatures up to that of RBS 4.4 |
| Ruby documentation | RDoc 8.0 or later, or YARD 0.9.40 or later |
| RubyGems, to install the gem | 3.3.21 or later. [Some earlier ones](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/compatibility.md#installers) work too. |
| TypeScript, to read JSDoc comments | 4.9 to 6.0, and 7.1 or a later 7 |
| [Node.js](https://nodejs.org/), to run TypeScript | 18 or later, and 20.16 or later for TypeScript 7 |
| C and C++ | Code that your Doxygen reads, in files with [these endings](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/c-and-cpp.md#files) |
| [Doxygen](https://www.doxygen.nl/), to read C and C++ comments | 1.9.1 or later |

- **What you document has to be declared,** and you write the declarations. Conveyance passes over a `.js` file that has no `.d.ts` file beside it.
- **TypeScript code and header-only C++ libraries don't need it.** They have the types and the comments in one place already.
- **Types in JSDoc comments can stop a move.** When TypeScript checks your `.js` files, it needs the types that are in their comments, so [you choose what becomes of them](https://github.com/setdef/Conveyance/blob/trunk/docs/explanation/types-in-jsdoc-comments.md).
- **A macro in a C or C++ declaration can stop a move.** When you declare functions as in `PRICE_API(long) discount(long cents, int percent);`, your `Doxyfile` has to [say what the macro stands for](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-c-and-cpp-comments.md#2-say-what-your-macros-stand-for).
- **Doxygen has to read your headers.** If `INPUT` in your `Doxyfile` lists only the folder of your source files, [add the one of your headers](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-c-and-cpp-comments.md#5-check-what-people-get). Otherwise, your pages lose the comments that moved.

[Compatibility](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/compatibility.md) has the details, such as Yarn's Plug'n'Play.

## Installation

### In a JavaScript package

With [npm](https://www.npmjs.com/):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm install --save-dev @setdef/conveyance
```
<!-- SPDX-SnippetEnd -->

Conveyance reads JSDoc comments with the [TypeScript](https://www.typescriptlang.org/) that is in your package. If it has none, add it with `npm install --save-dev typescript@7`.

Then type `npx conveyance` wherever this page has `conveyance`.

### In a Ruby project

With [Bundler](https://bundler.io/):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add conveyance --group development
```
<!-- SPDX-SnippetEnd -->

Then type `bundle exec conveyance` wherever this page has `conveyance`.

To have the command in every project, run `gem install conveyance` instead.

On Linux, every computer that runs Bundler in the project needs RubyGems 3.3.21 or later. Debian 12, Ubuntu 22.04, and AlmaLinux 9 come with an older one, so [update it first](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/install-conveyance.md#with-an-older-rubygems-on-linux).

### In a C or C++ project

You need Doxygen beside Conveyance, and neither npm nor Ruby. Go to a folder outside of your project, where Conveyance can stay. On a Mac, with [Homebrew](https://brew.sh/):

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

On Debian or Ubuntu:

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

The last line is for the terminal that is open. To keep the command, add the folder that you unpacked to your `PATH`.

### Other ways

[The installation guide](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/install-conveyance.md) also covers pnpm, Yarn, [mise](https://mise.jdx.dev/), and the [archives for Windows and for Alpine Linux](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/install-conveyance.md#from-an-archive).

## Usage

### Choose what moves

In your project's root, run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init
```
<!-- SPDX-SnippetEnd -->

It asks which comments move, and writes your answer into `.config/conveyance/config.kdl`. Commit that file, so that everybody's runs do the same. It is optional: without it, say what moves on the command line, as in the [example](#example).

In most projects, it is one line. This one is for a Ruby project whose pages RDoc builds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move { rdoc as=markdown }
```
<!-- SPDX-SnippetEnd -->

In a JavaScript package, the line is `move { jsdoc }`, and in a C or C++ project, `move { doxygen }`. If `init` says that the folder isn't a project's root, as in a project that Bazel or Visual Studio builds, [write the file yourself](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-c-and-cpp-comments.md#1-write-down-what-moves).

Is other people's code in your project? On the next line, list its folder, as in `leave "third_party"`, and no run changes it.

A [Rails](https://rubyonrails.org/) application with a JavaScript package at its root needs [more settings](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/settings.md):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move {
    // Ruby comments, from these folders onto the signatures in sig/.
    rdoc as=markdown {
        from "app" "lib"
    }
    // JSDoc comments, onto the .d.ts file beside each .js file.
    jsdoc
}
// Files that no run changes.
leave "lib/vendor" "sig/generated"
```
<!-- SPDX-SnippetEnd -->

### See what would move

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

It lists each comment that would move and where it would go, and never changes a file.

In a large project, the first run usually finds what you documented and never declared. Each line says where the comment is, what is wrong, and what to do:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
lib/price.rb:11: Price.free? has no declaration. Declare it in sig/price.rbs.
conveyance: changed no file: 1 of 2 doc comments can't move, and this version moves the others only once it can
```
<!-- SPDX-SnippetEnd -->

[How to fix what stops a move](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/fix-what-stops-a-move.md) has more about the messages. If there are too many for one sitting, move one folder at a time, with `conveyance move --only lib/shop`.

### Move the comments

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

Look at the change, and commit it. If you run `conveyance move` again, it finds nothing to do.

### Check in CI and before commits

Run `conveyance check` in CI. It exits with 1 when a doc comment would move, so the build fails until somebody runs `conveyance move`. There are guides for [CI](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/check-in-ci.md), and for [a hook that checks the files of each commit](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/check-before-a-commit.md).

### Update Conveyance

In a JavaScript package:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm install --save-dev @setdef/conveyance@latest
```
<!-- SPDX-SnippetEnd -->

In a Ruby project:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle update conveyance
```
<!-- SPDX-SnippetEnd -->

If your `Gemfile` has an upper limit for `conveyance`, such as `~> 0.2.8`, take it out first. After `gem install`, the command is `gem update conveyance`. If you unpacked an archive, put the one of the latest release in its place.

The [changelog](https://github.com/setdef/Conveyance/blob/trunk/CHANGELOG.md) lists what each version changed.

## Documentation

- [Tutorials](https://github.com/setdef/Conveyance/blob/trunk/docs/tutorials/README.md): a lesson of 15 minutes on a practice project, one each for Ruby, for JavaScript, and for C and C++.
- [How-to guides](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/README.md): steps for one task in your project, such as moving the comments of a [Ruby](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-ruby-comments.md), [JavaScript](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-javascript-comments.md), or [C or C++](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/move-c-and-cpp-comments.md) project, choosing folders, or checking in CI.
- [Reference](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/README.md): every command, flag, setting, and exit status, and which comments move.
- [Explanation](https://github.com/setdef/Conveyance/blob/trunk/docs/explanation/README.md): why comments belong on signatures, when to keep them in the code, and how Conveyance makes sure that none is lost.
- [Changelog](https://github.com/setdef/Conveyance/blob/trunk/CHANGELOG.md): what each version added, changed, and fixed.

[conveyance.setdef.com](https://conveyance.setdef.com/) has the documentation of the latest release.

## Getting help

Ask on [the Conveyance forum](https://forum.setdef.com/c/conveyance), and report problems there too. Say which command you ran, what it printed, and what `conveyance --version` prints. Report a vulnerability in private, as the [security policy](https://github.com/setdef/Conveyance/blob/trunk/SECURITY.md) says.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/Conveyance/blob/trunk/CONTRIBUTING.md) has the rules for a change to Conveyance.

## License

Conveyance is under the [MIT license](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/MIT.txt), and its documentation under [CC BY 4.0](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/CC-BY-4.0.txt). Neither license covers your project: the comments that Conveyance moves stay yours.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

All of Conveyance (its code, tests, and documentation, this README included) was requested. Agents built it from my goals and decisions, with little or no review of the diffs. In place of review, the project requires tests that run every line and branch of the app, a type check, and mutation testing once a week. Before each release, CI also moves the comments of published gems and npm packages and fails if a word is lost, and runs the app on macOS, Linux, and Windows. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
