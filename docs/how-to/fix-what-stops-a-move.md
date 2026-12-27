# How to fix what stops a move

This guide shows you what to do about each message of `conveyance move` and `conveyance check`. While there is one, [no file changes](../explanation/whole-moves.md#why-one-problem-stops-everything).

Find your message by a few words of it. Fix the messages at the top of the list first when they are about whole files, since Conveyance can only judge comments in files that it can read. Then run `conveyance check` again.

## Any project

### `has no declaration. Declare it in …`

The comment is about something that no signature file declares under that name.

- If callers may use it, add its declaration to the file in the message.
- If they may not, the comment isn't part of the contract. In Ruby, make the method private, or end its `def` line with `# :nodoc:`. On a line above the method, `:nodoc:` would hide the rest of the class as well. In JavaScript, don't export it, or start the comment with `/*`, so that it isn't a doc comment.
- If you think that it is declared, compare the names. The message has the full name, such as `Shop::Till#pay`, and a declaration in another class or module is another name.

If you see this for many comments at once, the project may lack signatures altogether. In Ruby, `rbs prototype rb` writes a first version from the code.

### `has a different comment on its declaration`

Both files have a comment, and they say different things. Decide what is true, write that in one of the two, and delete the other. If you make both the same, Conveyance takes the one in the code out.

### `has another comment at …. Keep one of the two`

Two comments are about one name, and a declaration has room for one. This happens when two files open a class and both describe it, or when two methods of one name are in the branches of an `if`. Put what matters from both into one comment, and delete the other.

In JavaScript, two doc comments one above the other count as two for the code below them. Join them.

### `gets a different comment at … for the same declaration`

One declaration stands for two things in the code, such as an `attr_accessor` in RBS for a reader and a writer. Make the two comments the same, or declare the two apart.

### `is declared at … and …. Keep one of them`

Several signature files declare the name, and none of them is at the same path as the code. Delete the declarations that are too many, or move one to the file in the message. If one of them is in a file that a tool writes, [list that file with `leave`](leave-files-alone.md) in the settings.

### `which declares … too, so … would get its comment`

One declaration stands for two things, and only one of them has a comment. After the move, readers would find it on both. If it is true of both, put the same comment on both. If it isn't, declare the two apart.

### `would read differently in the documentation after the move`

Conveyance compared the documentation before and after the move, and one entry wasn't the same.

- If the message is about a writer without a comment, such as `Till#total=`, the signature file has one `attr_accessor` for two methods, and the comment on the reader would end up on both. Declare them apart, with `attr_reader` and `attr_writer`, or give both methods the same comment.
- Otherwise, move the comment by hand, and look at the page.

### `not valid UTF-8`, `No such file or directory`, or `Permission denied`

These are about a whole file or folder. Do what the message says. If the folder is one that the settings list, look at [how it is spelled there](../reference/settings.md#how-conveyance-reads-the-file).

### `a link to a file outside the project`

Conveyance reads and writes only inside the project. Put the file itself in the place of the link, or [leave the link alone](leave-files-alone.md) in the settings.

### `changed after Conveyance read it`

Something saved the file while the run was going on, such as your editor or a formatter. Look at the change, and run the command again.

## Ruby projects

### `has a line that looks like a directive for a tool`

A line such as `# brakeman:ignore` may be for a program, which has to find it in the code, or may be documentation. Conveyance leaves [the directives that it can recognize for sure](../reference/ruby.md#lines-that-stay-in-the-ruby-file), and this isn't one of them.

- If it is for a tool, put it below a line that is only `#--`. It stays then, and RDoc doesn't print it:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```ruby
  # Takes payments in cents.
  #--
  # brakeman:ignore
  def pay(amount)
  end
  ```
  <!-- SPDX-SnippetEnd -->

- If it is documentation, move the comment onto its declaration by hand.

### `has text right below the reason for a directive`

The reason after `# rubocop:disable Style/Name --` may go on in the next line. If it does, indent that line. If the next line is documentation, put a line that is only `#` between the two.

### `has a type for RBS that would read differently`

RBS takes lines of the documentation, such as an example below `#: () -> Integer`, for more of the type. Write the documentation first, then a line that is only `#--`, and then the type:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Pays, and returns the total.
#--
#: (Integer) -> Integer
def pay(amount)
end
```
<!-- SPDX-SnippetEnd -->

### `has a line in its comment that Ruby takes a setting for the file from`

The comment is at the top of the file, and Ruby reads a word in it as the file's encoding or as another magic comment. If you mean it as one, put that line in a comment of its own above, with a blank line in between. If it is documentation, write the real setting at the top, such as `# encoding: UTF-8`.

### `has a line for an editor in its comment`

A line such as `# vim: set ft=ruby:` is in the doc comment. Put it in a comment of its own, with a blank line in between.

### `has a copyright notice in its comment`

Put the notice in a comment of its own above the documentation, with a blank line below it. It stays in the code then.

### `has a comment that an SPDX snippet starts or ends in`

Move the line with `SPDX-SnippetBegin` or `SPDX-SnippetEnd` out of the doc comment, to a line of its own.

### `which RDoc leaves out of the documentation`

The comment would go into a signature file that `exclude` in `.rdoc_options` matches or that a `.document` file doesn't list. RDoc wouldn't print it there. Add the signature files to the documentation: list `sig` in `.document` beside `lib`.

### `not valid Ruby` or `not valid RBS`

The message has the line. Correct the file. If it isn't meant to be Ruby, such as a template with the ending `.rb`, [leave the file alone](leave-files-alone.md) in the settings.

## JavaScript projects

### `has text in its comment, and also types or tags that TypeScript uses to check this file`

TypeScript checks this file, because of the settings file or the `@ts-check` in the message, and it [needs the types where they are](../explanation/types-in-jsdoc-comments.md). Split the comment: move the text to the declaration by hand, and leave a comment that has only the types. If the check can do without them, as when another file has them, delete them.

### `needs if it checks this file. That can depend on the settings in …`

Conveyance can't tell whether TypeScript checks the file, since the settings are outside the project. If it does, split the comment as for the message before this one. If it doesn't, put this in the project's `jsconfig.json` or `tsconfig.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{ "compilerOptions": { "checkJs": false } }
```
<!-- SPDX-SnippetEnd -->

### `links to …, which … doesn't have`

The comment has a `{@link}` to a name that the declaration file doesn't know, so the link would lead nowhere. Import or declare the name there. If readers don't need the link, write the name in backticks instead.

### `links to …, which nothing else in this file uses`

An import in the JavaScript file is there for a `{@link}` alone, and TypeScript would report it as unused after the move. Move the comment by hand, and delete the import.

### `is declared more than once`

The function has overloads, and Conveyance can't tell which of them the comment is about. Move it by hand onto the one that it describes. If it is true of all, put it on the first.

### `has a comment of its own. Write it as a @param tag`

The comment is on a parameter, as in `pay(/** How much. */ amount)`. Write it in the comment of the function, as `@param amount - How much.`

### `is declared behind other code`

Something else starts the line of the declaration, as in `export const till: { open(): void }`. Start a new line with it, so that a comment can go above.

### `since the type at … is from another file`

The value has a type that another file declares, and Conveyance writes only into the declaration file beside the code. Move the comment to the other file by hand. If it is about this value alone, start it with `/*`, and it stays.

### `has a directive for a tool in its comment`

A line such as `eslint-disable no-console` is in the doc comment. Put it in a comment that starts with `//` or `/*`.

### `has a license or copyright notice in its comment`

Put the notice in a comment of its own above the documentation, with a blank line below it.

### `is in an SPDX snippet`

The code has a license of its own, and the comment falls under it. Move the comment by hand, and copy the snippet's notice around it.

### `TypeScript can't read this`

The message has the line and TypeScript's reason. Correct the file. If it isn't meant to be JavaScript, [leave the file alone](leave-files-alone.md) in the settings.

### `there is no TypeScript` or `there is no node on your PATH`

Conveyance needs [both](../reference/javascript.md#typescript-and-nodejs) for JSDoc comments. Install the project's packages, or [Node.js](https://nodejs.org/). If only the Ruby comments matter in this job, run `conveyance check rdoc`, which needs neither.

### `the project's TypeScript doesn't start`

The packages may be those of another system, or Node.js may be too old: TypeScript 7 needs 20.16 or later. Delete `node_modules`, and install the packages on this computer.

## The command line and the settings file

These messages start with `conveyance:`, and say how to write what is wrong. Two of them need more than that:

- **`this project hasn't said what to move`:** run [`conveyance init`](../reference/command.md#conveyance-init), and commit the file that it writes.
- **`isn't a project's root`:** go to the folder that has the settings file, `lib` and `sig`, or `package.json`, or name it with `-C`.

## When nothing here helps

If a run ends with a stack trace and `a fault in Conveyance`, the fault isn't yours. Send what it printed to [the forum](https://forum.setdef.com/c/conveyance), and a file that shows it if you can.

If one comment stands in the way of many and you can't solve it now, [move the others with `--only`](move-in-parts.md), or [list the file with `leave`](leave-files-alone.md).
