# Conveyance

Conveyance moves each doc comment in your code onto the matching declaration in your signature files, and keeps it there.

[![Version on npm](https://img.shields.io/npm/v/@setdef/conveyance)](https://www.npmjs.com/package/@setdef/conveyance)
[![Version on RubyGems.org](https://img.shields.io/gem/v/conveyance)](https://rubygems.org/gems/conveyance)
[![License: MIT](https://img.shields.io/npm/l/@setdef/conveyance)](#license)
[![Documentation](https://img.shields.io/badge/docs-conveyance.setdef.com-blue)](https://conveyance.setdef.com/)

It is for Ruby projects with [RBS](https://github.com/ruby/rbs) signatures, and for JavaScript packages with `.d.ts` files that people write by hand.

In such a project, the contract of each method is in two files. For a method that takes a discount, the signature says that `percent` is an integer, and the comment above the code says that it can't be more than 50. Somebody who opens one of the files sees half. In JavaScript, an editor shows the people who use your package what is in the `.d.ts` file, and none of the comments in the `.js` file.

Conveyance puts each comment on its signature, and takes it out of the `.rb` or `.js` file. The code itself stays the same. When a comment can't move, Conveyance says why, and doesn't change any file.

## Alternatives

- **You can move the comments by hand.** Conveyance compares what the documentation says before and after a move, and stops when the two differ. Afterwards, `conveyance check` fails your build when somebody writes a doc comment above the code again.
- **`rbs annotate`,** a command of [RBS](https://github.com/ruby/rbs), copies the comments that [RDoc](https://github.com/ruby/rdoc) has read into your `.rbs` files. The comment in the code stays the original, and the copy is as old as the last time you ran the command.
- **[rbs-inline](https://github.com/soutaro/rbs-inline), [Sord](https://github.com/AaronC81/sord), and [`tsc --declaration`](https://www.typescriptlang.org/docs/handbook/declaration-files/dts-from-js.html)** write signature files from your code, and copy the comments into them. If you use one of these, keep your comments in the code. The next time the tool runs, it writes the signature files again.

[About doc comments on signatures](https://github.com/setdef/Conveyance/blob/trunk/docs/explanation/comments-on-signatures.md) has the case for the move, and what it costs you.

## Example

Here is a Ruby module with one method, in `lib/price.rb`:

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

The comment inside the method is about how the code works, so it is still in `lib/price.rb`.

On the command line, `rdoc` stands for the comments that RDoc and [YARD](https://yardoc.org/) read above Ruby code. `--as=markdown` converts them to Markdown, because that is what RDoc reads in a signature file. If YARD builds your pages, `--as=written` moves each comment as you wrote it.

In a JavaScript package, `conveyance move jsdoc` moves a comment from `price.js` onto the declaration in `price.d.ts`, where editors find it:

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

For a whole project, look at [Conveyance's signatures](https://github.com/setdef/Conveyance/tree/trunk/sig/conveyance), where Conveyance keeps the project's doc comments.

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

- **Everything that you document has to be declared.** Conveyance doesn't write declarations.
- **It doesn't read `.ts` files.** They have the types and the comments in one place already.
- **Types in JSDoc comments can stop a move.** When TypeScript checks your `.js` files, it needs the types that are in their comments, so [you choose what becomes of them](https://github.com/setdef/Conveyance/blob/trunk/docs/explanation/types-in-jsdoc-comments.md).

[Compatibility](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/compatibility.md) has the details, such as Yarn's Plug'n'Play.

## Installation

In a JavaScript package, with [npm](https://www.npmjs.com/):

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

In a Ruby project, with [Bundler](https://bundler.io/):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add conveyance --group development
```
<!-- SPDX-SnippetEnd -->

Then type `npx conveyance` or `bundle exec conveyance` wherever this page has `conveyance`.

To have the command in every project, run `gem install conveyance` instead.

On a Linux system whose RubyGems is older than 3.3.21, such as Debian 12 or Ubuntu 22.04, `bundle add` can't find the gem. [The installation guide](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/install-conveyance.md) says what to do there. It also covers pnpm, Yarn, mise, and an archive for a computer with neither npm nor RubyGems.

Conveyance takes up about 110 to 135 MB, depending on the system.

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

In a Ruby project whose pages RDoc builds, it is one line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move { rdoc as=markdown }
```
<!-- SPDX-SnippetEnd -->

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

It lists each comment and where it would go, and never changes a file.

Expect the first run in a large project to list problems instead. Each line says where the comment is, what is wrong, and what to do:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
lib/price.rb:11: Price.free? has no declaration. Declare it in sig/price.rbs.
conveyance: changed no file: 1 of 2 doc comments can't be placed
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

If your `Gemfile` has an upper limit for `conveyance`, such as `~> 0.2.8`, take it out first. After `gem install`, the command is `gem update conveyance`.

The [changelog](https://github.com/setdef/Conveyance/blob/trunk/CHANGELOG.md) lists what each version changed.

## Documentation

- [Tutorials](https://github.com/setdef/Conveyance/blob/trunk/docs/tutorials/README.md): a lesson of 15 minutes for Ruby, and one for JavaScript, on a practice project.
- [How-to guides](https://github.com/setdef/Conveyance/blob/trunk/docs/how-to/README.md): steps for one task in your project, such as moving its comments, choosing folders, or checking in CI.
- [Reference](https://github.com/setdef/Conveyance/blob/trunk/docs/reference/README.md): every command, flag, setting, and exit status, and which comments move.
- [Explanation](https://github.com/setdef/Conveyance/blob/trunk/docs/explanation/README.md): why comments belong on signatures, and how Conveyance makes sure that none is lost.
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
