# Conveyance

[![Release](https://img.shields.io/github/v/release/setdef/Conveyance)](https://github.com/setdef/Conveyance/releases/latest)
[![CI](https://img.shields.io/badge/CI-GitHub_Actions-blue)](https://github.com/setdef/Conveyance/actions/workflows/ci.yml?query=branch%3Atrunk)
[![Documentation](https://img.shields.io/badge/docs-conveyance.setdef.com-blue)](https://conveyance.setdef.com/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/MIT.txt)

Conveyance moves each doc comment in your code onto the declaration it documents in your signature files, and keeps it there. It is a command for the terminal, for [Ruby](https://www.ruby-lang.org/) projects with [RBS](https://github.com/ruby/rbs) files, and for [JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript) projects with [declaration files](https://www.typescriptlang.org/docs/handbook/declaration-files/introduction.html) (`.d.ts`) that people write by hand.

A signature says in types what a caller can rely on. A doc comment says the rest in words. With Conveyance, your readers find both in the signature file, and your implementation has only code and the comments about that code.

- **All or nothing.** When a comment has no declaration, or could go to more than one, `conveyance move` doesn't change any file. It prints every such comment, and why.
- **Safe to run again.** After Ctrl-C or a full disk, every comment is still in your project, and the same command finishes the move.
- **A check for CI and commit hooks.** `conveyance check` changes nothing, and fails when a comment would move.
- **It never runs your project's code.** It writes only inside your project, and doesn't use the network.

Other tools put comments and signatures together in other ways:

- `rbs prototype rb` and [`tsc --declaration`](https://www.typescriptlang.org/tsconfig/#declaration) write signature files from your code, with a copy of each comment. The comments stay in the code too.
- [RBS::Inline](https://github.com/soutaro/rbs-inline) reads types from comments in your Ruby files, so the types are beside the code.
- Conveyance is for signature files that you maintain by hand. Each comment is in one place, on its declaration.

## Example

In this Ruby project, `lib/shop/invoice.rb` has two doc comments in RDoc's markup:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```ruby
module Shop
  # What a customer owes.
  class Invoice
    # The total in cents, or +nil+ when there are no lines.
    def total
      # Prices include tax.
      lines.sum(&:cents) unless lines.empty?
    end
  end
end
```
<!-- SPDX-SnippetEnd -->

`sig/shop/invoice.rbs` has the types:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```rbs
module Shop
  class Invoice
    def total: () -> Integer?
  end
end
```
<!-- SPDX-SnippetEnd -->

Move the comments:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```console
$ conveyance move rdoc --as=markdown
conveyance: reading the project
conveyance: working out the moves
conveyance: writing the files
lib/shop/invoice.rb:2: Shop::Invoice -> sig/shop/invoice.rbs:2
lib/shop/invoice.rb:4: Shop::Invoice#total -> sig/shop/invoice.rbs:3
conveyance: moved 2 doc comments
```
<!-- SPDX-SnippetEnd -->

Now `sig/shop/invoice.rbs` has both comments, and `+nil+` is `` `nil` `` in Markdown:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```rbs
module Shop
  # What a customer owes.
  class Invoice
    # The total in cents, or `nil` when there are no lines.
    def total: () -> Integer?
  end
end
```
<!-- SPDX-SnippetEnd -->

The comment inside the method is about the code, so it stays in `lib/shop/invoice.rb`:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```ruby
module Shop
  class Invoice
    def total
      # Prices include tax.
      lines.sum(&:cents) unless lines.empty?
    end
  end
end
```
<!-- SPDX-SnippetEnd -->

## Compatibility

Conveyance runs on these systems, and brings the Ruby that it runs on:

| System | Oldest version |
| - | - |
| macOS on Apple silicon | macOS 26 |
| Windows on x64 | Windows 11 |
| Linux on x64 with glibc | glibc 2.28, as in Debian 10, Ubuntu 20.04, and AlmaLinux 8 |
| Linux on x64 with musl | musl 1.2.5, as in Alpine 3.20 |

On another system, such as Linux on ARM64 or a Mac with an Intel processor, `gem install` answers `Could not find a valid gem 'conveyance'`. npm, pnpm, and Yarn install the package all the same, and its command prints a message such as `conveyance: there is no build for linux-arm64.` and exits with 1.

It moves comments in these languages:

| | Ruby | JavaScript |
| - | - | - |
| Comments | those that [RDoc](https://ruby.github.io/rdoc/) documents | [JSDoc](https://jsdoc.app/) comments, as [TypeScript](https://www.typescriptlang.org/) reads them |
| From, onto | `.rb` files, RBS files | `.js`, `.jsx`, `.mjs`, and `.cjs` files, the declaration files beside them |
| Versions | code that Ruby 4.1 can parse, whatever Ruby your project runs on | TypeScript 4.9 to 6.0, and 7.1 or a later 7 |
| Your computer needs | nothing more | [Node.js](https://nodejs.org/), and with TypeScript 7, Node.js 20.16 or later |

To show the comments that moved, RDoc has to be 8.2 or later, and [YARD](https://yardoc.org/) 0.9.47 or later.

Conveyance doesn't move comments in TypeScript's `.ts` files, whose declaration files the compiler writes.

## Installation

Each way installs the same app, which brings the Ruby that it runs on. Choose the one that fits your project:

- [npm, pnpm, or Yarn](#with-npm-pnpm-or-yarn), for a project with a `package.json`
- [RubyGems or Bundler](#with-rubygems), for a Ruby project
- [mise](#with-mise), for a project that pins its tools in `mise.toml`
- [an archive](#from-an-archive), on a computer without Ruby or Node.js

### With npm, pnpm, or Yarn

With [Node.js](https://nodejs.org/) 18 or later, add [`@setdef/conveyance`](https://www.npmjs.com/package/@setdef/conveyance) to your project's development dependencies, with the command of your package manager:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
npm install --save-dev @setdef/conveyance
pnpm add -D @setdef/conveyance
yarn add -D @setdef/conveyance
```
<!-- SPDX-SnippetEnd -->

Then run it as `npx conveyance`, `pnpm exec conveyance`, or `yarn conveyance`. Where this README says `conveyance`, write one of these:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
npx conveyance --version
pnpm exec conveyance --version
yarn conveyance --version
```
<!-- SPDX-SnippetEnd -->

To run it once, without installing it:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
npx @setdef/conveyance check
```
<!-- SPDX-SnippetEnd -->

Or install it for every project on your computer:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
npm install --global @setdef/conveyance
```
<!-- SPDX-SnippetEnd -->

npm downloads the app as a second package, for your system only. Don't turn optional dependencies off, since that package is one. [Yarn](https://yarnpkg.com/) 4 waits a day after a release before it installs it.

### With RubyGems

With Ruby 3.0 or later, and the [RubyGems](https://rubygems.org/) 3.2.3 or later that comes with it, install [`conveyance`](https://rubygems.org/gems/conveyance):

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
gem install conveyance
```
<!-- SPDX-SnippetEnd -->

Or add it to your project with [Bundler](https://bundler.io/), and run it as `bundle exec conveyance`:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
bundle add conveyance --group development
bundle exec conveyance --version
```
<!-- SPDX-SnippetEnd -->

RubyGems downloads the gem for your system, and compiles nothing. The Ruby that comes with macOS, 2.6, is too old, and its `gem install` answers `Could not find a valid gem`.

### With mise

[mise](https://mise.jdx.dev/) installs the app for everyone who works on a project, and in CI. Add it to the project's `mise.toml`:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```toml
[tools]
"github:setdef/Conveyance" = { version = "latest", strip_components = 1, bin_path = "." }
```
<!-- SPDX-SnippetEnd -->

By default, mise passes over a release that is less than 24 hours old. To keep everyone on one version, write it in place of `latest`.

> **Warning:** Keep `strip_components` and `bin_path`. Without them, mise puts the app's `ruby` and `gem` on your `PATH`, and not `conveyance`.

### From an archive

On macOS or Linux, download the archive for your system, unpack it, and link the command into a folder on your `PATH`. On a Mac:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
mkdir -p ~/.local/opt ~/.local/bin
curl -fsSL https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-arm64-darwin.tar.gz | tar -xz -C ~/.local/opt
ln -s ~/.local/opt/Conveyance-arm64-darwin/conveyance ~/.local/bin/conveyance
```
<!-- SPDX-SnippetEnd -->

On Linux, write `x86_64-linux` in place of `arm64-darwin`, or `x86_64-linux-musl` on a system with musl, such as Alpine. If your shell can't find `conveyance` afterward, add `~/.local/bin` to your `PATH`.

macOS stops the app when you downloaded the archive in a web browser. Run `xattr -dr com.apple.quarantine ~/.local/opt/Conveyance-arm64-darwin` once.

On Windows, in [PowerShell](https://learn.microsoft.com/powershell/), download the archive and unpack it:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```powershell
curl.exe -fsSLO https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-x64-mingw-ucrt.zip
Expand-Archive -LiteralPath Conveyance-x64-mingw-ucrt.zip -DestinationPath "$HOME\.local\opt"
```
<!-- SPDX-SnippetEnd -->

Then add `%USERPROFILE%\.local\opt\Conveyance-x64-mingw-ucrt` to your `Path`: open **Edit environment variables for your account** from the Start menu, and choose **Path**. Open a new terminal.

### Updating

| How you installed it | How to update |
| - | - |
| npm | `npm install --save-dev @setdef/conveyance@latest` |
| pnpm | `pnpm add -D @setdef/conveyance@latest` |
| Yarn | `yarn add -D @setdef/conveyance@latest` |
| `gem install` | `gem update conveyance` |
| Bundler | `bundle update conveyance` |
| mise, with `latest` | `mise upgrade` |
| an archive | Delete its folder, and download and unpack the archive again. The link and your `PATH` stay as they are. |

### Characters in arguments on Windows

On Windows, some characters in an argument, such as a path, can change on the way to Conveyance. These do:

| How you run it | In PowerShell | In Git Bash |
| - | - | - |
| the gem's command | `&`, `\|`, `<`, `>`, `^`, `%`, `'`, `"` | `'` |
| npm's command | `"` | none |
| the app from the `.zip` file | `'`, `"` | `'` |

In `cmd.exe`, put a path that has `&`, `|`, `<`, `>`, `^`, or `'` in double quotes, and it arrives as you typed it.

## Usage

In your project's root folder, write the project's settings file. Conveyance asks what to move, and how:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
conveyance init
```
<!-- SPDX-SnippetEnd -->

See what would move, move it, and look at the change:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
conveyance move --dry-run
conveyance move
git diff
```
<!-- SPDX-SnippetEnd -->

When `conveyance move` says that a comment has no declaration, declare what it documents in the signature file, and run the command again. In a large project, move one folder at a time:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```sh
conveyance move --only lib/shop
```
<!-- SPDX-SnippetEnd -->

In a repository with several projects, run Conveyance for each, such as `conveyance move -C gems/shop`. `conveyance --help` prints every command, flag, and exit status.

### Settings

The settings file is `.config/conveyance/config.kdl`, in [KDL](https://kdl.dev/). Commit it, so that every person, hook, and CI job moves the same comments. It lists what to move: `rdoc`, for Ruby, `jsdoc`, for JavaScript, or both. This is what `conveyance init rdoc --as=markdown` writes:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```kdl
move { rdoc as=markdown }
```
<!-- SPDX-SnippetEnd -->

Conveyance reads Ruby code in `lib/` and signatures in `sig/`. An application with code in other folders lists them:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```kdl
move {
    rdoc as=markdown {
        from "app" "lib"
        to "sig"
    }
}
```
<!-- SPDX-SnippetEnd -->

The comments in `app/models/order.rb` then go to `sig/models/order.rbs`.

A project with both languages lists both:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```kdl
move {
    rdoc as=markdown
    jsdoc
}
```
<!-- SPDX-SnippetEnd -->

One run then moves the comments of both, and a problem in either keeps it from changing any file. To move or check one of them alone, name it: `conveyance check rdoc`.

To leave files and folders alone, such as vendored code and signature files that a tool writes, list them after `move`:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```kdl
move { rdoc as=markdown }
leave "lib/shop/vendor" "sig/generated"
```
<!-- SPDX-SnippetEnd -->

Their comments stay, and no comment goes onto a declaration in them.

You can do without the file: `conveyance move rdoc --as=markdown` and `conveyance move jsdoc` say it all. For both, `--as` takes the kind too: `conveyance move rdoc jsdoc --as rdoc=markdown`.

### In a commit hook

With [pre-commit](https://pre-commit.com/), add this to `.pre-commit-config.yaml`:

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```yaml
repos:
  - repo: local
    hooks:
      - id: conveyance
        name: Doc comments are on the signatures
        entry: conveyance check --quiet --only
        language: system
```
<!-- SPDX-SnippetEnd -->

In a project that installs Conveyance with npm, write `npx conveyance` as the start of `entry`, and with Bundler, `bundle exec conveyance`. pre-commit adds the names of the staged files after `--only`, so the hook checks only those. In any other hook, run `conveyance check --quiet`, which checks the whole project.

### In CI

Run `conveyance check`. It exits with 0 when every comment is in place, with 1 when `conveyance move` would fix the project, and with 2 when a person has to fix something first. A job for [GitHub Actions](https://docs.github.com/actions):

<!-- SPDX-SnippetBegin -->
<!--
  SPDX-SnippetCopyrightText: 2026 setdef
  SPDX-License-Identifier: MIT-0
-->
```yaml
name: Doc comments
on: push
permissions:
  contents: read
jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - run: |
          curl -fsSL https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-x86_64-linux.tar.gz | tar -xz -C "$RUNNER_TEMP"
          "$RUNNER_TEMP/Conveyance-x86_64-linux/conveyance" check
```
<!-- SPDX-SnippetEnd -->

In a project that has Conveyance in its `package.json` or its `Gemfile`, install the project's dependencies with `npm ci` or `bundle install`, and run `npx conveyance check` or `bundle exec conveyance check` in place of the download. In a JavaScript project with the download, install the project's packages first, with a step such as `npm ci`. In a project with both languages, a job without Node.js can run `conveyance check rdoc`. The job takes the newest release each time. To stay on one version, write `releases/download/v` and the version in place of `releases/latest/download`.

## Ruby projects

Conveyance moves the comments that RDoc prints: those on public classes, modules, methods, attributes, and constants. Comments on private methods, license headers, magic comments, and directives to tools such as [RuboCop](https://rubocop.org/) stay in the code. It reads the project's `.rdoc_options` and `.document` files, as RDoc does.

### `markdown` or `written`

RDoc reads the markup of your project in Ruby files, but it reads every comment in a signature file as Markdown. So you choose how your comments move, with `as` in the settings file or `--as` on the command line:

| Your pages | Choose | What happens to a comment |
| - | - | - |
| RDoc builds them, and your comments are in RDoc's markup, TomDoc, or RD | `as=markdown` | Conveyance converts it to Markdown, so its page reads as before or as near to it as RDoc's Markdown can. |
| YARD builds them | `as=written` | It stays as you wrote it, and so does its page. |
| Your project has its comments in Markdown | either | It stays as you wrote it. With `as=markdown`, Conveyance also converts RDoc's directives, such as `:call-seq:`. |

With `as=written`, RDoc's pages show other markup as text. `+nil+` has its plus signs, and a labeled list becomes a paragraph:

| In the comment | RDoc's page with `as=markdown` | RDoc's page with `as=written` |
| - | - | - |
| `+nil+` | `nil` | +nil+ |
| `[tax] comes last` | a list with the label "tax" | [tax] comes last |

> **Warning:** RDoc hides the text between `#--` and `#++` in a Ruby file, and not in a signature file. With `as=written`, RDoc's pages show that text. With `as=markdown`, it is in the source of the HTML page, and `ri` prints it. Conveyance says so when a comment has such text, before and after the move. Take out what nobody should read before you publish your pages.

To compare the two on one file, run `conveyance move rdoc --as=written --only lib/shop/invoice.rb`, build your pages, and undo it with Git.

## JavaScript projects

Conveyance pairs each `.js` file with the declaration file beside it: `invoice.js` with `invoice.d.ts`, `invoice.mjs` with `invoice.d.mts`, and `invoice.cjs` with `invoice.d.cts`. It moves the comments on what the file exports, as you wrote them. Editors then show them to people who import the module, and [TypeDoc](https://typedoc.org/) prints them from the declaration files.

What an exported value has counts too, also when the file makes the value somewhere else. A comment on a method of `Till` moves with `export const till = new Till()`, and also with `makeTill()`, `spare`, or `open ? new Till() : null` in place of `new Till()`, and when a later line has `till = new Till()`.

These stay in the `.js` file, and `conveyance check` doesn't report them:

- comments on what the file doesn't export;
- comments in what an exported function returns, such as those on the methods in `export const makeTill = () => ({ open() {} })`;
- comments on what an exported value has, when the code to the value goes through something that Conveyance doesn't follow, such as a loop, or a parameter that is a class, as in `makeFrom(Till)`;
- comments on the methods of a class that an exported object has under its name, as in `export const parts = { Till }`, and in what a function from another file gets, as in `export const till = wrap({ open() {} })`. They move when the declaration file declares what they are on, such as `till.open`. For what `wrap` gets, that declaration can't have another comment;
- comments with only types, such as `/** @extends {Setting<number>} */`;
- comments that declare a type, with `@typedef`, `@callback`, or `@import`;
- comments about the whole file, and directives such as `// @ts-ignore`.

A comment on what an exported value has stops the move when the declaration file has the value's type from another file, as with `import { Till } from "./till.js"`. Conveyance moves comments only between two files that are beside each other. Move the comment by hand to where the type declares it, or start it with `/*` to keep it in the `.js` file.

### Where TypeScript has to be

Conveyance reads your comments with your project's TypeScript, so install the project's packages before you run it:

| Your package manager | Where Conveyance finds TypeScript |
| - | - |
| [npm](https://www.npmjs.com/), [pnpm](https://pnpm.io/), or [Yarn](https://yarnpkg.com/), with a `node_modules` folder | in the project's `node_modules` folder, or in one above it, as in a monorepo |
| Yarn with Plug'n'Play | among the project's packages. If a message says that TypeScript 7 is in a zip file, run `yarn unplug --all typescript`. |
| pnpm with Plug'n'Play | nowhere, since it can't read pnpm's `.pnp.cjs`. Have pnpm make a `node_modules` folder instead. |

### When TypeScript checks your `.js` files

With `checkJs` or `// @ts-check`, TypeScript takes types from the comments in a `.js` file, and never from the declaration file beside it. A comment such as `@param {number} sum The total.` has both text and types that the check uses, so it stops the move, and the message says where the check is turned on. Move the text by hand and leave the types, or take the types out.

When a `jsconfig.json` or `tsconfig.json` is in a folder above the project, up to the top of its Git repository, Conveyance takes the check to be on, because it doesn't read settings there. If the check is off, write `"checkJs": false` in the project's `jsconfig.json` or `tsconfig.json`.

### If the JSDoc tool builds your pages

> **Warning:** The [`jsdoc`](https://github.com/jsdoc/jsdoc) command reads your `.js` files and not your declaration files. After a move, its pages lose every comment that moved, and a class without a comment has no page. To keep the comments on your pages, build them with TypeDoc, from the declaration files.

## Documentation

- [RubyGems.org](https://rubygems.org/gems/conveyance) and [npm](https://www.npmjs.com/package/@setdef/conveyance) list the releases of the gem and of the package.
- [conveyance.setdef.com](https://conveyance.setdef.com/) has this README, the changelog, and the security policy, for trunk, where the next release comes from, and for the newest release of each minor version after 0.2.5.
- [The changelog](https://github.com/setdef/Conveyance/blob/trunk/CHANGELOG.md) says what changed in each release, breaking changes marked.
- [`conveyance.usage.kdl`](https://github.com/setdef/Conveyance/blob/trunk/conveyance.usage.kdl) describes the command line as a [Usage](https://usage.jdx.dev/) spec, from which `usage` writes shell completions and a man page.
- [`conveyance.schema.kdl`](https://github.com/setdef/Conveyance/blob/trunk/conveyance.schema.kdl) describes the settings file.

In this README, each link to a file on GitHub leads to trunk, which can have changes that your version doesn't. The files of your version are in the app you unpacked, in its `app` folder.

## Reporting problems

Ask questions and report problems on [the Conveyance forum](https://forum.setdef.com/c/conveyance). Include the command you ran, what it printed, both lines of `conveyance --version`, and the smallest project that shows the problem. Report a vulnerability privately, as [the security policy](https://github.com/setdef/Conveyance/blob/trunk/SECURITY.md) says.

## Contributing

[CONTRIBUTING.md](https://github.com/setdef/Conveyance/blob/trunk/CONTRIBUTING.md) says how to run the tests, commit a change, and license it.

## License

Conveyance's code is under the [MIT License](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/MIT.txt), and its documentation under [CC BY 4.0](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/CC-BY-4.0.txt), copyright setdef. The examples in this README are under [MIT-0](https://github.com/setdef/Conveyance/blob/trunk/LICENSES/MIT-0.txt), so you can copy them without a notice. The app also contains Ruby, and gems and Rust libraries by other people. To read their licenses and copyright notices, start at [`notices/LICENSE-DEPENDENCIES.txt`](https://github.com/setdef/Conveyance/blob/trunk/notices/LICENSE-DEPENDENCIES.txt), which your copy has in the app's `app` folder. It lists each gem and library, and says where the notices of Ruby and of Rust's standard library are.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

Conveyance's code, tests, and documentation, this README included, were requested. AI agents built them, with little or no review from a person. In place of review, the project's rules require tests of every line and branch, and every change has to pass those tests, RuboCop, Steep, RubyCritic, and `reuse lint`. The app of each release has to move a sample project's comments on macOS, Windows, and Linux before it goes out. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
