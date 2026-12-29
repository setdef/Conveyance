<!-- `bundle exec rake references:write` writes this page, from conveyance.schema.kdl and tasks/references/settings.md.erb. -->

# The settings file

`.config/conveyance/config.kdl`, in a project's root, lists what `conveyance move` and `conveyance check` are about in the project. It is written in [KDL](https://kdl.dev/), version 2. [`conveyance init`](command.md#conveyance-init) writes one, with `move` alone.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
// A Rails application with a JavaScript package at its root.
move {
    rdoc as=markdown {
        from "app" "lib"
        to "sig"
    }
    jsdoc
}
leave "lib/shop/vendor" "sig/generated"
```
<!-- SPDX-SnippetEnd -->

| Word | Where it goes | What comes after it |
| - | - | - |
| [`move`](#move) | On a line of its own | Braces |
| [`rdoc`](#rdoc) | In the braces of `move` | `as`, and then braces if you need them |
| [`as`](#as) | Right after `rdoc` | `=markdown` or `=written` |
| [`from`](#from) | In the braces of `rdoc` | One or more paths |
| [`to`](#to) | In the braces of `rdoc` | One or more paths |
| [`jsdoc`](#jsdoc) | In the braces of `move` | Nothing |
| [`doxygen`](#doxygen) | In the braces of `move` | Nothing |
| [`leave`](#leave) | On a line of its own | One or more paths |

## How Conveyance reads the file

- **The file is optional.** Without it, the command line has to say what moves. With it, a kind on [the command line](command.md) picks one of those in the file, and a form there counts in place of the one in the file. [Ruby comments](ruby.md), [JSDoc comments](javascript.md), and [Doxygen comments](c-and-cpp.md) have pages of their own.
- **A mistake in the file stops every run** of `move` and `check` before Conveyance reads the project, and [the message](../how-to/fix-what-stops-a-move.md#the-command-line-and-the-settings-file) says how to write the word that is wrong.
- **Each word can be there once.** To give several folders, write them after one `from`.
- **A folder with this file is a project's root,** whatever else it has. Conveyance never looks for the file in another folder.
- **Every path starts from the project's root,** uses `/` on every system, and is spelled as on disk, capitals included. It can't lead out of the project. A path is a name and never a pattern, so `*` is a character like any other. `.` is the root itself.

## `move`

What moves onto its declaration: each kind of comment, by the tool that reads it. A comment of a kind that isn't here stays where it is. While no kind is here, `move` and `check` stop, and say that the project hasn't said what to move.

### `rdoc`

The comments that RDoc documents in `.rb` files, onto the declarations in `.rbs` files. YARD's comments move with it too, since RDoc reads the same ones. It needs `lib/` and `sig/`, or the folders in `from` and `to`.

#### `as`

How the comments read in the signature files. `markdown` converts them to Markdown, the only markup that RDoc reads there, for pages that RDoc builds. `written` leaves them as they are, for pages that YARD builds.

- **Values:** `markdown`, `written`
- **Required:** yes

#### `from`

The folders of the code, each with the folders in it. Without `from`, that is `lib`.

#### `to`

The folders of the signatures, each with the folders in it. Without `to`, that is `sig`. A comment goes to the signature file at the same path in one of these folders: from `app/models/order.rb`, with `from "app"`, to `sig/models/order.rbs`. When that file doesn't declare what the comment documents, the comment goes to the one file that does.

### `jsdoc`

The JSDoc comments in `.js`, `.jsx`, `.mjs`, and `.cjs` files, as the project's TypeScript reads them, onto the declaration files beside them. They always move as they are written.

### `doxygen`

The Doxygen comments in C and C++ source files, such as `.c` and `.cpp`, onto the declarations in the project's headers. They always move as they are written. Files that the project's `Doxyfile` leaves out stay as they are.

## `leave`

Files and folders that no run changes, such as vendored code and generated signature files. The comments in them stay, and no comment goes onto a declaration in them. A comment that only such a file declares stays too. `move` and `check` report no problem about any of these. A path where there is nothing isn't a mistake, so you can list a file before a tool writes it.
