# How to fix what stops a move

This guide shows you what to do about each message of `conveyance move` and `conveyance check`. While there is one, this version [doesn't move the other comments either](../explanation/whole-moves.md#why-one-comment-holds-up-the-others).

Find your message by a few words of it. Fix the messages at the top of the list first when they are about whole files, since Conveyance can only judge comments in files that it can read. Then run `conveyance check` again.

## Any project

### `has no declaration. Declare it in …`

The comment is about something that no signature file declares under that name.

- If callers may use it, add its declaration to the file in the message.
- If they may not, the comment isn't part of the contract. In Ruby, make the method private, or end its `def` line with `# :nodoc:`. On a line above the method, `:nodoc:` would hide the rest of the class as well. In JavaScript, don't export it. In C and C++, make the function `static`, or put it in an unnamed namespace. In JavaScript, C, and C++, you can also start the comment with `/*`, so that it isn't a doc comment. Do that for a C function that can't be `static` because something outside of your code calls it by its name, such as an interrupt handler, `WinMain`, or the `setUp` of a test with Unity.
- If the message says `in a new header`, no header has the name of the C or C++ source file. Make that header, or declare the function in one that the source file includes. The comment goes into the one that you choose.
- If you think that it is declared, compare the names. The message has the full name, such as `Shop::Till#pay` or `shop::Till::pay`, and a declaration in another class, module, or namespace is another name.

If you see this for many comments at once, the project may lack signatures altogether. In Ruby, `rbs prototype rb` writes a first version from the code.

### `has a different comment on its declaration`

Both files have a comment, and they say different things. Decide what is true, write that in one of the two, and delete the other. If you make both the same, Conveyance takes the one in the code out.

If the declaration has one comment in front and another behind it, as with `///<`, put these two together first.

In C and C++, the header often has one sentence and the source file has the details. Doxygen prints the two as one, so nobody notices that they are apart. Put both in the header, the sentence first, and delete the comment in the source file.

### `has another comment at …. Keep one of the two`

Two comments are about one name, and a declaration has room for one. This happens when two files open a class and both describe it, or when two methods of one name are in the branches of an `if`. In C and C++, it happens when a function is written once for each system, in the branches of an `#if` or in files such as `unix.c` and `windows.c`. Put what matters from both into one comment, and delete the other. What is true on one system alone is worth a sentence there.

In JavaScript, C, and C++, two doc comments one above the other count as two for the code below them, also when one of them has a `\fn`. Join them.

### `gets a different comment at … for the same declaration`

One declaration stands for two things in the code, such as an `attr_accessor` in RBS for a reader and a writer, or `extern int paid, owed;` in a header. Make the two comments the same, or declare the two apart.

### `is declared at … and …. Keep one of them`

Several signature files declare the name, and none of them is where Conveyance looks first: in Ruby, at the same path as the code, and in C and C++, in the header with the same name. Delete the declarations that are too many, or move one to the file in the message. If one of them is in a file that a tool writes, [list that file with `leave`](leave-files-alone.md) in the settings.

### `which declares … too, so … would get its comment`

One declaration stands for two things, and only one of them has a comment. After the move, readers would find it on both. If it is true of both, put the same comment on both. If it isn't, declare the two apart.

### `would read differently in the documentation after the move`

Conveyance compared the documentation before and after the move, and one entry wasn't the same.

- If the message is about a writer without a comment, such as `Till#total=`, the signature file has one `attr_accessor` for two methods, and the comment on the reader would end up on both. Declare them apart, with `attr_reader` and `attr_writer`, or give both methods the same comment.
- If the message is about a C or C++ variable, look for a declaration of several, such as `extern int paid, owed;`. Doxygen gives a comment there to the first alone. Declare each on a line of its own.
- If the message is about a method of a C++ class template, look for a `\fn` with the template's parameters in the name, as in `\fn T Drawer<T>::take(T a)`. Doxygen doesn't find the method by that name inside of the class. Write `\fn T Drawer::take(T a)`.
- Otherwise, move the comment by hand, and look at the page.

### `not valid UTF-8`, `No such file or directory`, or `Permission denied`

These are about a whole file or folder. Do what the message says. If a file in another encoding isn't yours to change, as in code that you copied from elsewhere, [leave it alone](leave-files-alone.md) in the settings. If the folder is one that the settings list, look at [how it is spelled there](../reference/settings.md#how-conveyance-reads-the-file).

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

## JavaScript, C, and C++ projects

### `is declared behind other code`

Something else starts the line of the declaration, as in `export const till: { open(): void }` or `int open(void); int close(void);`. Start a new line with it, so that a comment can go above.

### `has a directive for a tool in its comment`

A line such as `eslint-disable no-console` or `NOLINT` is in the doc comment. Put it in a comment that starts with `//` or `/*`.

### `has a license or copyright notice in its comment`

Put the notice in a comment of its own above the documentation, with a blank line below it.

### `is in an SPDX snippet`

The code has a license of its own, and the comment falls under it. Move the comment by hand, and copy the snippet's notice around it.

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

### `since the type at … is from another file`

The value has a type that another file declares, and Conveyance writes only into the declaration file beside the code. Move the comment to the other file by hand. If it is about this value alone, start it with `/*`, and it stays.

### `TypeScript can't read this`

The message has the line and TypeScript's reason. Correct the file. If it isn't meant to be JavaScript, [leave the file alone](leave-files-alone.md) in the settings.

### `there is no TypeScript`, `there is no node on your PATH`, or `there is no node.exe on your PATH`

Conveyance needs [both](../reference/javascript.md#typescript-and-nodejs) for JSDoc comments. Install the project's packages, or [Node.js](https://nodejs.org/). If only the Ruby comments matter in this job, run `conveyance check rdoc`, which needs neither.

### `the project's TypeScript doesn't start`

The packages may be those of another system, or Node.js may be too old: TypeScript 7 needs 20.16 or later. Delete `node_modules`, and install the packages on this computer.

## C and C++ projects

### `is a macro, and Doxygen takes it for the name of a function`

The function is declared through a macro with parentheses, as in `TILL_API(int) till_pay(long amount);`. Say what the macro stands for in the project's `Doxyfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
MACRO_EXPANSION = YES
PREDEFINED      = "TILL_API(x)=x"
```
<!-- SPDX-SnippetEnd -->

If the project has no `Doxyfile`, make one in its root with these two lines. Your pages need the same settings to show the function under its name.

### `and Doxygen doesn't take that for the same thing`

The header in the message has the name, and Doxygen takes that declaration for another one than the function in the source file. Look at both:

- **If it is another function,** such as an overload, or one for another program, declare yours too, in the header that the message has for it.
- **If the types of the parameters are written in two ways,** write them the same in both. Doxygen compares the words, so `unsigned` isn't `unsigned int`, and `string` isn't `std::string`.
- **If a `\cond` is above the declaration,** it hides the declaration from your pages, so a comment there would be hidden too. Take the declaration out of it. If the function isn't for callers, start the comment in the source file with `/*`, and it stays.
- **If the parameters are in the old style,** as in `int pay(amount) int amount; { … }`, write the types in the parentheses, in both files.

### `but Doxygen doesn't take the two for the same thing, because of the macro …`

A macro keeps the function and its declaration apart, such as an `UNUSED` that only the source file has, as in `void till_log(UNUSED int level)`. Write what the message has for it in the project's `Doxyfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
MACRO_EXPANSION = YES
PREDEFINED      = "UNUSED="
```
<!-- SPDX-SnippetEnd -->

With nothing behind the `=`, Doxygen leaves the macro out. For several macros, write each in quotes, with a space in between.

### `is used like a macro here`

The comment is above the call of a macro, as in `EXPORT_SYMBOL(till_pay);`. Only you know what the macro makes:

- **If it makes nothing that needs documentation,** start the comment with `/*`, and it stays.
- **If it makes something that callers use,** write the first `PREDEFINED` of the message in the project's `Doxyfile`, with `MACRO_EXPANSION = YES`. Change the types to those that yours has, and the place of the `x` if the name isn't the first argument. The comment then goes onto the declaration in the header, such as `extern int till_limit;` for `TILL_LIMIT(till_limit);`.
- **If only this file uses what it makes,** write the second one, with `static`. The comment stays then.

### `where the call of … has no semicolon`

The comment is below the call of a macro, such as `module_init(till_start)`, and the code after the comment starts with a word that could be part of that call, as in `BOOL till_pay(long amount)`. Put a semicolon behind the call. If your compiler doesn't accept one there, write what the message has in the project's `Doxyfile`, such as `PREDEFINED = "module_init(...)=;"` with `MACRO_EXPANSION = YES`.

### `is code that Doxygen documents nothing with`

The comment is above something that never has an entry on a page: a `static_assert`, an `extern "C" {`, another name for a namespace, or an `import`. If it is about the function below, put it right above that function. Otherwise, start it with `/*`, and it stays.

If the code does declare something, a macro in it keeps Doxygen from seeing that. [Say what the macro stands for](#is-a-macro-and-doxygen-takes-it-for-the-name-of-a-function) in the project's `Doxyfile`.

### `is in a branch of an #if that is another way to write part of a declaration`

The branches of an `#if` have different beginnings for one function, and the comment is in a branch after the first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```c
#ifdef TILL_WIDE
long
#else
/** Returns the money in the till, in cents. */
int
#endif
till_total(void)
{
    return 0;
}
```
<!-- SPDX-SnippetEnd -->

Conveyance [reads only the first of such branches](../explanation/the-copy-that-doxygen-reads.md#why-a-copy). Put the comment above the `#if`, and it moves. If the first branch is `static`, put that one last, or Conveyance takes the function for one that only its file can use. To keep the comment where it is, start it with `/*`.

### `has a comment on one of its parameters`

The comment is in the parentheses, as in `int pay(int amount /**< How much. */)`, or behind them in the old style of C, as in `int amount; /**< How much. */` below `int pay(amount)`. Write it in the comment of the function, as `\param amount How much.`

### `has a comment behind it, and its declaration`

The comment is behind a variable, as in `int paid = 0; ///< In cents.`, so it goes behind the declaration, where other code is in the way. Give the declaration a line that ends with it.

### `is a namespace that several headers open`

None of those headers has the same name as the source file, so Conveyance can't tell which one is for the comment. Move it by hand to the header that people read first. If it is about this source file alone, start it with `/*`, and it stays.

### `a { has no }`

Conveyance reads the code of every branch of an `#if`, and in this file, a brace stays open in what it read. Usually, a macro stands for the other half, such as a `BLOCK_END` for `}`, or one branch opens more braces than another. Write the brace itself, and have every branch leave the same ones open. If you can't change the file, [leave it alone](leave-files-alone.md) in the settings.

### `there is no doxygen on your PATH`, `there is no doxygen.exe on your PATH`, or `is Doxygen 1.9.0, and Conveyance reads …`

Conveyance needs [Doxygen 1.9.1 or later](../reference/compatibility.md#c-and-c-projects) for the comments in C and C++. Install it with your package manager, where it is called `doxygen`, or from [its download page](https://www.doxygen.nl/download.html). If you installed it a moment ago, open a new terminal. If only the comments in another language matter in this job, name their kind, as in `conveyance check jsdoc`.

### `doesn't say its version of Doxygen` or `doesn't start`

Conveyance found a `doxygen` on your `PATH`, at the path in the message, and it didn't answer to `doxygen --version`. Run that command in the project's folder, and solve what it says.

- **If a version manager such as mise or asdf put it there,** it may lack a version for this folder. Set one with that tool.
- **If the file is damaged, or for another system,** install Doxygen again.
- **If you have another Doxygen that works,** put its folder in front on your `PATH`.

### `ended before it had read the project's files, three times`

Doxygen stopped with an error, and Conveyance had tried it three times. Install another version of Doxygen, such as the newest.

### `Conveyance makes a folder in the project while it runs, and that failed`

Doxygen reads a copy of your files, which Conveyance makes in the project's root for as long as the run takes. The end of the message has the reason. Make sure that you may write there, and that the disk has space.

## The command line and the settings file

These messages start with `conveyance:`, and say how to write what is wrong. Two of them need more than that:

- **`this project hasn't said what to move`:** run [`conveyance init`](../reference/command.md#conveyance-init), and commit the file that it writes.
- **`isn't a project's root`:** go to the folder that has the settings file, `lib` and `sig`, `package.json`, or a file such as `CMakeLists.txt`, or name it with `-C`.

## When nothing here helps

If a run ends with a stack trace and `a fault in Conveyance`, the fault isn't yours. Send what it printed to [the forum](https://forum.setdef.com/c/conveyance), and a file that shows it if you can.

If one comment stands in the way of many and you can't solve it now, [move the others with `--only`](move-in-parts.md), or [list the file with `leave`](leave-files-alone.md).
