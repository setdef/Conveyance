<!-- `bundle exec rake references:write` writes this page, from conveyance.usage.kdl and tasks/references/command.md.erb. -->

# The `conveyance` command

Moves each doc comment in a project's implementation onto the matching declaration in its signature files, and removes it from the implementation. When a comment can't move, Conveyance says which one, why, and what to do. No comment gets lost, and the code stays the same. Running it again is always safe.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance [FLAGS] <SUBCOMMAND>
```
<!-- SPDX-SnippetEnd -->

| Command | What it does |
| - | - |
| [`move`](#conveyance-move) | Move doc comments onto their declarations |
| [`check`](#conveyance-check) | Exit with 1 if a doc comment would move |
| [`init`](#conveyance-init) | Write the project's settings file |
| [`help`](#conveyance-help) | Print the help, or a command's |

Without a command, `conveyance` prints a short introduction on standard error, and exits with 2.

More about [Ruby comments](ruby.md), [JSDoc comments](javascript.md), [Doxygen comments](c-and-cpp.md), [the settings file](settings.md), and [what a run prints](output.md) is on pages of their own.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
# Choose what moves, and how
conveyance init
# Look first
conveyance move --dry-run
# Move the comments that the settings list
conveyance move
# Move them in a project without settings
conveyance move rdoc --as=markdown
# Keep them there, in CI or a pre-commit hook
conveyance check
```
<!-- SPDX-SnippetEnd -->

## `conveyance move`

Moves doc comments onto their declarations, and lists the moves. When a comment can't move, it says which one, why, and what to do, and exits with 2. This version moves the others only once that one can move.

Without a kind, it moves every kind that the project's settings list. In a project without a settings file, give the kind, and `--as` for `rdoc`.

To read `jsdoc` comments, Conveyance needs Node.js, and TypeScript 4.9 to 6.0, or 7.1 or a later 7. It looks for TypeScript in the project and in the folders above it, in `node_modules` or in what Yarn's Plug'n'Play installed. Pages that the JSDoc tool builds from `.js` files lose the comments that move.

To read `doxygen` comments, Conveyance needs Doxygen 1.9.1 or later on your `PATH`. It gives Doxygen a copy of the project's files, and of the project's `Doxyfile` only the settings that say how to read code and comments, such as `PREDEFINED`. Files that the `Doxyfile` leaves out, as with `EXCLUDE`, stay as they are.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance move [FLAGS] [kind]…
```
<!-- SPDX-SnippetEnd -->

**`[kind]…`** is one of `rdoc`, `jsdoc`, `doxygen`. `rdoc`: what RDoc documents in `.rb` files, from `lib/` onto the RBS in `sig/`, or between the folders in the settings. `jsdoc`: JSDoc comments in `.js`, `.jsx`, `.mjs`, and `.cjs` files, onto the `.d.ts`, `.d.mts`, or `.d.cts` files beside them. `doxygen`: Doxygen comments in C and C++ source files, onto the declarations in the headers. Without a kind, those that the settings list.

Its flags are [`--as`](#--as), [`--only`](#--only), [`-n, --dry-run`](#-n---dry-run), besides [those of every command](#flags).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
# Move what the settings list
conveyance move
# Without settings, for pages that RDoc builds
conveyance move rdoc --as=markdown
# Without settings, for pages that YARD builds
conveyance move rdoc --as=written
# Move a JavaScript project's comments onto its .d.ts files
conveyance move jsdoc
# Move a C or C++ project's comments onto its headers
conveyance move doxygen
# Without settings, in a project with Ruby and JavaScript
conveyance move rdoc jsdoc --as rdoc=markdown
# Move the comments of one gem of a monorepo
conveyance move -C gems/shop
# Move one folder's comments
conveyance move --only lib/shop
# Try a form on one file, without settings
conveyance move rdoc --as=markdown --only lib/shop/invoice.rb
```
<!-- SPDX-SnippetEnd -->

## `conveyance check`

Lists what `conveyance move` would move, without moving it, and exits with 1 if that is anything, for CI and commit hooks. When a comment can't move, it says why, and exits with 2.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance check [--as <form>] [--only <path>…] [kind]…
```
<!-- SPDX-SnippetEnd -->

**`[kind]…`** is one of `rdoc`, `jsdoc`, `doxygen`. `rdoc`: what RDoc documents in `.rb` files, from `lib/` onto the RBS in `sig/`, or between the folders in the settings. `jsdoc`: JSDoc comments in `.js`, `.jsx`, `.mjs`, and `.cjs` files, onto the `.d.ts`, `.d.mts`, or `.d.cts` files beside them. `doxygen`: Doxygen comments in C and C++ source files, onto the declarations in the headers. Without a kind, those that the settings list.

Its flags are [`--as`](#--as), [`--only`](#--only), besides [those of every command](#flags).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
# In CI
conveyance check
# In a CI job for one kind, such as a job without Node.js
conveyance check rdoc
# In a hook, to print nothing when no comment would move
conveyance check --quiet
# In a hook, for the files of a commit
conveyance check --quiet --only lib/shop/invoice.rb
```
<!-- SPDX-SnippetEnd -->

## `conveyance init`

Writes `.config/conveyance/config.kdl`, where `move` and `check` read what moves in the project. It never changes one that is there. In a terminal, it asks what the command line leaves open. Without a terminal, or with `--no-input`, it writes nothing, says what is missing, and exits with 2.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance init [--as <form>] [kind]…
```
<!-- SPDX-SnippetEnd -->

**`[kind]…`** is one of `rdoc`, `jsdoc`, `doxygen`. `rdoc`: what RDoc documents in `.rb` files, from `lib/` onto the RBS in `sig/`, or between the folders in the settings. `jsdoc`: JSDoc comments in `.js`, `.jsx`, `.mjs`, and `.cjs` files, onto the `.d.ts`, `.d.mts`, or `.d.cts` files beside them. `doxygen`: Doxygen comments in C and C++ source files, onto the declarations in the headers. Without a kind, `init` asks about each that the folder can have.

Its flags are [`--as`](#--as), besides [those of every command](#flags).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
# Answer questions
conveyance init
# Ask nothing, for pages that RDoc builds
conveyance init rdoc --as=markdown
# Ask nothing, for pages that YARD builds
conveyance init rdoc --as=written
# Ask nothing, for a JavaScript project
conveyance init jsdoc
# Ask nothing, for a C or C++ project
conveyance init doxygen
# Ask nothing, for a project with Ruby and JavaScript
conveyance init rdoc jsdoc --as rdoc=markdown
```
<!-- SPDX-SnippetEnd -->

## `conveyance help`

Print the help, or a command's.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance help [command]
```
<!-- SPDX-SnippetEnd -->

**`[command]`** is one of `move`, `check`, `init`. The command that the help is about.

## Flags

A flag of a command goes after the command, and a flag of every command can go in front of it too. When a flag is there twice, the last one counts, except that each `--only` adds its paths.

### `--as`

Says how `rdoc` comments move, and needs `rdoc` on the command line too. `jsdoc` and `doxygen` comments always move as they are written.

`markdown` converts them to Markdown, for pages that RDoc builds, since RDoc reads every comment in a signature file as Markdown. `written` leaves them as they are, for pages that YARD builds.

RDoc hides what is between `#--` and `#++` in a Ruby file, and not in a signature file. As written, RDoc's pages then show that text. As Markdown, it is in the source of the page, and `ri` prints it.

For a run of `move` or `check`, a form given here counts in place of the one in the settings. With more than one kind, write `--as rdoc=markdown`.

- **Usage:** `--as <form>`
- **Values:** `markdown`, `written`, `rdoc=markdown`, `rdoc=written`
- **Commands:** [`move`](#conveyance-move), [`check`](#conveyance-check), [`init`](#conveyance-init)

### `--only`

Leaves alone every comment outside these files and folders. Every word after it is a path, up to the next flag, so write the kind in front of it. Each path starts from the current folder, whatever `-C` is, and something has to be there. A comment is inside when its file or its declaration's file is, so a commit hook can give the files of a commit. A problem with a comment outside doesn't stop the run. A file that Conveyance can't read stops it, wherever the file is.

- **Usage:** `--only <path>…`
- **Commands:** [`move`](#conveyance-move), [`check`](#conveyance-check)

### `-n, --dry-run`

Write nothing; print what would move.

- **Commands:** [`move`](#conveyance-move)

### `-C, --project`

Works on the project in this folder, not the current one. The folder has to be the project's root, since Conveyance doesn't look in the folders above it.

- **Usage:** `-C --project <dir>`
- **Commands:** every command

### `-q, --quiet`

Leaves out the summary, how many files a `Doxyfile` leaves out, what a run is doing, and the moves that were made. `check` and `--dry-run` still list what would move, and a run that fails still says why.

- **Commands:** every command

### `--no-input`

Never asks a question. Only `init` asks any, and with this flag it says what is missing instead.

- **Commands:** every command

### `-h, --help`

Print help, or a command's help after its name.

- **Commands:** every command

### `-V, --version`

Print the version, and the Ruby it runs on.

- **Commands:** none, so it goes in front of a command or stands alone

## Exit status

In a [CI job](../how-to/check-in-ci.md) or a [Git hook](../how-to/check-before-a-commit.md), anything but 0 is a failure.

| Status | Meaning |
| - | - |
| `0` | Conveyance did what the command line asks for. After `check`, that means that no doc comment would move. |
| `1` | After `check` only: at least one doc comment would move, and there is no problem. |
| `2` | There is a problem, such as a comment that can't move or a mistake on the command line, and standard error says what it is. |
| `126` | The command that npm or RubyGems installs can't start the app, which is there, such as a program that may not run. The command says so on standard error. |
| `127` | The command that npm or RubyGems installs can't find the app, as when npm left out the package of your platform, or there is none. The command says so on standard error. |
| `130` | Ctrl-C (SIGINT) stopped the run. Run the same command again to finish. |
| `143` | SIGTERM stopped the run. Run the same command again to finish. |

On macOS and Linux, the signal ends the program, and a shell gives such an ending the number in the table. On Windows, the program exits with the number.

## When a comment can't move

A comment can't move when [something is wrong with it or its declaration](../how-to/fix-what-stops-a-move.md), when Conveyance can't read a file, or when a program that it needs, such as Doxygen, is missing. The pages about each kind of comment say that such a thing stops the move.

In every 1.x release:

- **`move` and `check` exit with 2,** and say which comments can't move, or which file or program is in the way, why, and what to do. With `--quiet`, `move` says at least that some can't.
- **No comment is lost,** and none goes onto something that it isn't about.
- **The code stays the same.** `check` and `move --dry-run` don't change any file.

A minor release can change these:

| What | In this version |
| - | - |
| The other comments of the run, after `move` | They stay too, whatever their kind. |
| The moves that could be made, in the output of `check` and `move --dry-run` | They aren't in it. |
| The output of `move --quiet` | It has a line for each problem. |
| Which comments move, as when Conveyance learns to read more of what people write | Those that the pages about [Ruby](ruby.md), [JSDoc](javascript.md), and [Doxygen](c-and-cpp.md) comments describe. |

So after an update, `check` can fail in a project where it passed before.

To move all of the comments or none in every 1.x release, run `check` first, and don't run `move` when it exits with 2. ([How to do that in a script](../how-to/move-all-or-none.md))
