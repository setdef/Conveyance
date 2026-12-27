# Ruby comments

`rdoc` comments move from a project's Ruby files onto the declarations in its RBS files. RDoc says what a doc comment is and what it documents, by the project's `.rdoc_options` and `.document` files. RBS says what is declared, and where.

## Files

| Files | Which |
| - | - |
| Implementation | Every `.rb` file in `lib`, or in the folders that the settings have as [`from`](settings.md#from) |
| Signatures | Every `.rbs` file in `sig`, or in the folders that the settings have as [`to`](settings.md#to) |

Conveyance passes over the files that RDoc passes over when it documents the whole project:

- files in a folder named `test` or `spec`
- files that match `exclude` in `.rdoc_options`
- files that a `.document` file leaves out
- files and folders whose names start with a dot

When a comment belongs in a signature file that RDoc passes over, the move stops. A file that Ruby or RBS can't parse stops it too, unless RDoc passes over the file.

## Comments that move

A comment moves when RDoc prints it in the documentation of one of these:

| In the Ruby file | The name in messages |
| - | - |
| A class or a module | `Shop::Till` |
| A constant | `Shop::RATE` |
| An instance method, an alias, or an attribute | `Shop::Till#pay` |
| A class method, also one in `class << self` or after `module_function` | `Shop::Till.open` |
| `initialize` | `Shop::Till.new` |

A comment above several attributes, as in `attr_reader :total, :limit`, goes onto the declaration of each, and counts as one doc comment.

These comments stay in the Ruby file, and Conveyance doesn't mention them:

- a comment inside a method
- a comment on something that RDoc doesn't document, such as a private method, a method with `# :nodoc:`, or one that `define_method` makes
- a comment on `include`, `extend`, or `require`
- the comment on an `attr_writer`, when an `attr_reader` of the same name has one, since RDoc prints only the first
- a copyright notice with a blank line below it

## The declaration that a comment goes onto

A comment goes onto the declaration with its name. The name `Shop::Till.new` is that of `def initialize`, and `def self?.add` has the name of an instance method and that of a class method. An `interface` declares nothing that a comment can go onto.

When several files declare the name, Conveyance looks in this order:

1. The file at the same path in a folder of signatures: `sig/shop/till.rbs` for `lib/shop/till.rb`.
2. The only other file that declares it.

When neither settles it, [the move stops](../how-to/fix-what-stops-a-move.md#is-declared-at--and--keep-one-of-them). In one file, the first declaration of a name counts.

The comment goes right above the declaration and its annotations. When the declaration has the same comment already, the comment only leaves the Ruby file. When it has a different one, the move stops.

## As written

With [`written`](settings.md#as), a comment keeps every character. Each line of a `=begin` comment gets a `#`.

## As Markdown

With [`markdown`](settings.md#as), a comment is converted when RDoc would read it wrong in a signature file, where it takes every comment for Markdown. A comment that is in Markdown already moves as it is. The markup is the one that RDoc uses for the file: RDoc's, or the one in `markup` in `.rdoc_options` or in a `:markup:` line, such as TomDoc or RD.

| RDoc's markup | In the signature file |
| - | - |
| `= Till` | `# Till` |
| `+float+` or `<tt>a + b</tt>` | `` `float` `` or `` `a + b` `` |
| `*bold*` and `_emphasis_` | `**bold**` and `*emphasis*` |
| `{the site}[https://example.com]` | `[the site](https://example.com)` |
| Code, indented by two spaces | Code, indented by four spaces |
| `1. one`, `* one`, or `- one` | The same mark |
| `a. one` | A paragraph that starts with `a.` |
| `cents:: The money.` | `cents`, and `:   The money.` on the next line |
| A code fence or a Markdown table | The same, though RDoc prints it as text in a Ruby file |
| `:call-seq:` | The calls as code, above the rest |
| [Text between `#--` and `#++`](../explanation/markdown-and-as-written.md#text-that-was-hidden) | An HTML comment at the end |
| Other directives of RDoc's, such as `:category:` | The same HTML comment |
| `:include: notes.txt` | The line itself. Conveyance doesn't open the file. |

- **Each line stays a line,** and lists keep their marks. A blank line goes in between two blocks that have none.
- **YARD's tags stay as they are,** one to a line.
- **Markup never stops the move.** What Markdown can't say takes the nearest form. A comment in RD or TomDoc that RDoc can't print moves as it is written.

## Lines that stay in the Ruby file

When a comment that moves also has lines that a program reads where they are, those lines stay:

| Lines | Where they stay |
| - | - |
| Directives of RDoc's about the code below: `:startdoc:`, `:stopdoc:`, `:enddoc:`, `:doc:`, and `:nodoc:`, and `:markup:` in the first comment of a file | In the comment's place |
| Directives of RuboCop, Standard, SimpleCov, Steep, Sorbet's `typed:`, rbs-inline, Syntax Tree, mutant, Stryker, pym, and RubyMine's `noinspection` | Below a line `#--`, which hides them from RDoc |
| Types for RBS: `# @rbs` and `#:` | Below a line `#--`, except a `#:` type of one line, which RDoc doesn't print anyway |
| Magic comments above the code, such as `# frozen_string_literal: true` | In the comment's place |

For example, this comment has a line for RuboCop:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Takes payments in cents.
# rubocop:disable Style/Documentation
class Till
end
```
<!-- SPDX-SnippetEnd -->

After the move, that line is all that is left:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
#--
# rubocop:disable Style/Documentation
class Till
end
```
<!-- SPDX-SnippetEnd -->

A line `#--` alone can stay too, where a comment such as a license header is above the one that moved. RDoc would take the header for the documentation of the code otherwise.

When a line looks like a directive and Conveyance can't tell whose it is, [the move stops](../how-to/fix-what-stops-a-move.md#has-a-line-that-looks-like-a-directive-for-a-tool).

## License notices

A comment in an [SPDX snippet](https://spdx.github.io/spdx-spec/v2.3/file-tags/) takes a copy of the snippet's notice along, and the copy in the signature file covers that comment alone. The snippet in the Ruby file stays. A copyright notice in the doc comment itself stops the move.

## What Conveyance doesn't do in Ruby projects

- It doesn't add a declaration that is missing, or change a type.
- It doesn't remove the blank lines around a comment that moved.
- It doesn't move anything from a signature file back.
- It doesn't run the project's code.
