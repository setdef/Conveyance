# Ruby

How the comments that RDoc prints move from a project's Ruby files onto the declarations in its RBS files. [How Conveyance takes a language](languages.md) covers what isn't about Ruby. The behavior of RDoc and RBS described here was read from the source of RDoc 8.2.0 and RBS 4.4.0, or seen by running them.

## Who answers what

**RDoc says what a doc comment is and what it documents.** Conveyance has RDoc parse the Ruby files and takes the comments from the classes, methods, attributes, and constants that RDoc would print. A comment on a private method or in a `Data.define` block isn't there, so it stays where it is. `.rdoc_options` counts, because its `markup` and `visibility` change the answer.

**RDoc's settings say which files are in the documentation.** RDoc passes over a file that `exclude` in `.rdoc_options` matches, one that a `.document` file leaves out, and folders named `spec` and `test`. Conveyance leaves those files alone too. A comment that belongs in such a signature file stops the move, since it would be in no documentation there. The method in RDoc that picks the files walks the disk, so Conveyance picks them again by the same rules from the paths it has, and a test compares the two. RDoc matches `exclude` with a path from the root of the disk when it is run without arguments, and with a relative path otherwise. When either would leave a file out, so does Conveyance.

**RBS says what is declared and where.** RDoc reads RBS files too, but it merges the declarations with one name, and it doesn't say where a declaration's annotations start. A comment has to go above those.

**Names join the two.** Each declaration gets the names RDoc would use: `initialize` is `new`, a `self?` method is both a singleton and an instance method, and an attribute that is written also has its writer's name. A class and a constant with one name are one entry, so the comment on `Coin = Data.define(:size)` can go onto `class Coin < Data`.

## Text

The person who runs Conveyance chooses one of two forms for every comment, and one object for each makes the text that goes to the signature file. What goes, what stays, and how Conveyance tells that a comment arrived are the same for both.

**A comment moves whole.** Hidden sections and RDoc's directives move too, except for [a directive about the code below the comment](#what-stays-in-the-ruby-file). A hidden section with nothing but other tools' directives in it stays, since that is the form in which Conveyance leaves them.

**Conveyance compares text, not pages.** RDoc misreads every comment in a signature file that isn't in Markdown, and some markup has no Markdown that prints the same, so comparing two pages would stop most moves. Conveyance compares the text of each entry's comment, as RDoc has it, with the text that was to go there. That shows a comment under the wrong name, one that RDoc drops, and one that another comment hid. It doesn't show a conversion that prints badly. Only the tests of the conversion compare pages.

**As written** (`AsWritten`), a comment keeps every character.

**As Markdown** (`AsMarkdown`), a comment is converted, whatever it has in it, and markup never stops the move. Only a comment that RDoc misreads in a signature file is converted: one in another markup, or one with a directive of RDoc's, a hidden section, or a first line of only `##`, which RDoc takes for the mark of a comment and RBS doesn't. RDoc finds the directives.

- A call sequence becomes code above the rest, since RDoc prints it in place of the method's name.
- Hidden sections and the other directives go into one HTML comment at the end. In their place, the comment would split a paragraph or a list that RDoc reads as one. An HTML page has them in its source alone, but `ri` prints them. A link reference such as `[hidden]: # (text)` would hide them from `ri` too, but it can't have a blank line in it.
- A line that is a comment to RD, such as `# # Ask the bank.`, goes into an HTML comment of its own above that one. RDoc's parser drops the line, so a parser built on it keeps the line. Conveyance can't look for these lines before it parses the comment, since a line with a `#` in a code fence is code.
- A label of several words is in bold. RDoc's Markdown takes a line for a label only when it is one word or all in one piece of markup, and the list would be lost otherwise. Conveyance has RDoc parse each label to find out.
- An `:include:` line stays as text, since the file can be outside the project.
- A comment in RD or TomDoc that RDoc can't print moves as it is written, such as one in RD with a `<<<` line, or one in TomDoc with an indented line of only `Examples`.

**Each comment says where readers find its hidden sections,** and the run counts them. The form alone doesn't tell: a comment that RDoc can't print moves as it is written in either form, and its hidden sections then show on the page.

**A converted comment keeps its lines.** RDoc prints a paragraph without its line breaks, but people read the comment in the signature file too, where YARD tags mean nothing once they are joined. RDoc's parser keeps the lines of a paragraph, so each becomes a line of Markdown, however long, and each item of a list keeps its bullet or number. An item with a letter becomes a paragraph that starts with the letter, since RDoc's Markdown has no lists with letters. A number in its place would lose text: RDoc also takes the initial in a line such as `R. E. Tarjan` for the mark of an item. What changes is what Markdown writes differently, such as `+code+`, and the indentation of code and of a list in a list. A blank line is added between two blocks that have none, since a list or a block of code right below a paragraph is part of the paragraph in RDoc's Markdown. Only a list in an item can be right below the item's text.

**A code fence is code, and a Markdown table is a table, in every markup.** RDoc prints them as text in every markup but Markdown, which is a fault of RDoc. Conveyance converts a comment as RDoc would read it without that fault.

RDoc's parser would take the lines of a fence for its own markup, such as a list where some code has a `*`. So Conveyance puts one word in place of each block before RDoc parses the comment, and puts the block back in the result. RDoc's Markdown decides what a block is. When it doesn't read some lines as one block of code or one table, they stay text, with backslashes where Markdown would read them as markup. So does a block in a place where the Markdown that Conveyance writes can't have one: in a labeled list, or in a quotation.

The cells of a table are in the comment's markup, like the text around the table, so `+nil+` in a cell becomes `` `nil` ``. A fence moves as it was written. In an item of a list, both are indented by four spaces for each list, since RDoc's Markdown reads a block there only at that depth. A table has a blank line on each side, because RDoc's Markdown reads one right below a paragraph as part of the paragraph.

RDoc has a converter to Markdown. Its output often reads differently when RDoc reads it back: it leaves characters unescaped that Markdown takes for markup, and writes code as HTML. It also fills paragraphs and gives every bullet the same mark. Conveyance builds on the converter and corrects those cases. Some comments can't be written in the Markdown that RDoc reads, such as a labeled list whose items have several paragraphs. They take the nearest form.

## What stays in the Ruby file

- **RDoc's directives about the code below the comment.** RDoc shows or hides everything after a `:startdoc:` until the class ends, even when the line is in the comment on one method. It applies `:nodoc:` and `:doc:` to the class around the comment as well as to what the comment documents, so a `:nodoc:` in the comment on a nested class hides the methods and constants after that class, and not the class. If one of these left with the comment, RDoc would document other code than before. `:markup:` stays only in a file's first comment, where RDoc takes it for all the comments in the file. In any other comment it is about that comment alone. These lines are above the `#--` for other tools' directives, since RDoc doesn't follow a directive below one. RDoc's parser finds them, so an escaped or a hidden one is text and moves.
- **Directives for other tools,** such as RuboCop's. RDoc prints these as documentation, so they stay below a `#--`, and Conveyance leaves them out of what RDoc reads. A line counts only when all of it is in the form that the tool reads: `# typed: true` stays, and `# typed: whether to cast` is documentation. The lines that a directive goes on in, indented more, stay with it.
- **Magic comments.** Ruby reads `frozen_string_literal` only above a file's code, so below the code it is documentation. Ruby finds an encoding anywhere in the first line, even in a sentence, so Conveyance doesn't rely on the form of a line alone. It compares each file's code before and after the move, as Prism reads it, and stops when they differ.
- **A `#--` alone, below another comment.** RDoc gives code the nearest comment above it, even across blank lines. When a class's comment leaves, a license header above it would become the documentation of the class. RDoc reads the `#--` as an empty comment, so the header stays a header. A bare `#` would do the same, but RuboCop's `Layout/EmptyComment` removes it.

Conveyance stops at a line that may be a directive and may not, such as `# brakeman:ignore`, or `# rubocop:disable` with a sentence after it. Nobody can list every tool, so it goes by the form of the line. Asking is better than a guess, since the comparison can't show a wrong one. The directive of a tool stops working in an RBS file, and documentation that stays in `lib/` is missing from both sides of the comparison. Some tools, such as Reek and Solargraph, find a directive after other text too, so Conveyance also stops at theirs in the middle of a line. When the reason for a directive has text right below it that isn't indented, nothing shows whether that text is more of the reason, and Conveyance stops there too.

YARD's tags and directives, such as `@param` and `@!visibility`, are written for the documentation, so they move with the comment. `@abstract` is one of them. Sorbet reads it too, and Conveyance doesn't ask which of the two it is for.

For the types that RBS reads in comments, such as `# @rbs skip`, Conveyance doesn't rely on the form of the lines alone. It has RBS read the comment and then the lines that would stay, and stops when a type differs, because a type that loses its second line is often still a valid type.

RDoc opens the file in an `:include:` line as it takes a comment apart, and the file can be outside the project. Conveyance puts a backslash in front of the directive in each comment right before RDoc does that, so that RDoc takes the line for text. RDoc's parser finds the comments, so one behind code on the same line is safe too.

## Licenses

**A comment in an SPDX snippet takes the snippet's notice along.** The snippet in the Ruby file still covers the code, and a copy of its notice covers the text that moved, and nothing else. In the RBS file, the start mark and the notice are a separate comment, and the blank line below it keeps them out of the documentation. The comment that moved comes next, and its last line, `[SPDX-SnippetEnd]: #`, ends the snippet.

That end mark is a Markdown link reference that nothing uses, which RDoc prints nowhere. An ordinary comment can't do its work: above the declaration, RBS would take it for documentation, and below the declaration, it would put the signature under the notice as well. An HTML comment is hidden in a browser, but `ri` prints it.

One snippet around several declarations would be shorter. It would also cover every signature between them.

**A copyright notice without SPDX tags stays with its file.** RDoc takes a copyright header for the documentation of whatever comes first. When a blank line is below it, Conveyance leaves it. When it is in the comment right above some code, nothing shows where the notice ends and the documentation starts, so Conveyance stops and says which comment it is.

## Traps

- **A `# :nodoc:` line above a method hides the rest of the class in that file.** RDoc applies the directive to the class around it, so it documents nothing below the line, and those comments stay where they are. `def pay # :nodoc:` hides that method alone. RDoc lifts the directive before it reads the next file, so a comment on the class in an RBS file is still printed. Conveyance has RDoc's parser read one file at a time, and has to lift it the same way.
- **RDoc changes a file's text before its parser gets it.** It drops an Emacs mode line, such as `# -*- mode: ruby -*-`, from the top, and then the magic comments that are at the top without it. It looks for `:markup:` in the first comment left, so with a line that RDoc would drop still there, it reads Markdown as its own markup. RDoc also picks its parser by a `markup:` in the first three lines, and with `rd` there, it doesn't document the classes in the file. Conveyance runs the parsers itself, so it calls RDoc's methods for these steps, and a test compares the result with what RDoc reads from a file on disk.
- **RDoc doesn't read a comment on a class alias in RBS,** such as `class Register = Till`, so Conveyance doesn't count it as a declaration.
- **RDoc prints the first comment on a method or a constant, and passes over the rest.** `self.new` and `initialize` are one method to it, and so are two methods in the branches of an `if`. When the first comment leaves, the second takes its place, so the move stops. A class is different: RDoc prints every comment on it.
- **RDoc documents a file that Ruby can't parse.** Prism guesses at the rest of the file, and RDoc goes by that guess, so a comment could move onto the wrong name. Conveyance parses each file that RDoc reads first, and stops when one isn't valid Ruby. A template that has the name of a Ruby file is one, and the way past it is to have RDoc leave it out.
- **RDoc prints a list in an item twice** when its Markdown has no blank line above that list and the outer list has one anywhere. A list in a list is right below its item only when the outermost list is without blank lines.
- **RDoc forgets the encoding of a list's text in Markdown** when a blank line is in the list, and then prints `--`, `...`, and `(c)` as they are. Everywhere else it makes a dash, an ellipsis, and a copyright sign of them, so the tests that compare pages take the two forms for the same.
- **RDoc drops the space of a line break in Markdown** beside some characters outside ASCII, such as a dash, and keeps it in its own markup. Conveyance writes that space as `&#32;`.
- **RDoc publishes methods below a `private` line in an RBS file.** It follows only `private` in front of a `def`.

## What it doesn't do

- It doesn't move comments on `include` and `extend`, or on `require`.
- It doesn't remove the blank lines around a comment that moved.
- It doesn't change what a signature file says about types, or add a declaration that is missing.
