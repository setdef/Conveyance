# Move a gem's comments

In this tutorial, we take a Ruby class of four methods whose comments are in its code and whose types are in a signature file, and bring the two together. Along the way, we read a message from Conveyance and act on it, look at what a move changes, and see how a check catches the next comment that lands in the code.

It takes about 15 minutes. You need [Ruby](https://www.ruby-lang.org/) 3.0 or later, [Git](https://git-scm.com/), an editor, and a terminal. If you know what a class and a method are, you know enough Ruby.

## Install Conveyance

Type `ruby --version`. If it says 2.6, as with the Ruby that comes with macOS, install a newer Ruby first, because that one's `gem` can't find Conveyance.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install conveyance
```
<!-- SPDX-SnippetEnd -->

Let's check that the command is there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance --version
```
<!-- SPDX-SnippetEnd -->

It prints two lines: the version of Conveyance, and the Ruby inside it, which can be another one than yours.

## Make a gem to practice on

We are going to work on a till, the drawer that a shop keeps its money in. Make a folder for it, with a folder for the code and one for the signatures:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir till
cd till
mkdir lib
mkdir sig
git init --quiet
```
<!-- SPDX-SnippetEnd -->

First, the code. Save this as `lib/till.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# A till that takes payments in cents.
#
#   till = Till.new(500)
#   till.pay(250)
#   till.total # => 750
class Till
  # The money in the till, in cents.
  attr_reader :total

  # Opens a till with +float+ cents in it.
  def initialize(float)
    @total = float
  end

  # Adds +amount+ cents, and returns the new total. Raises ArgumentError
  # unless +amount+ is positive.
  def pay(amount)
    raise ArgumentError, "amount must be positive" unless amount.positive?

    # Nothing is added when the line above raises.
    @total += amount
  end

  # Takes all the money out, and returns how much it was.
  def empty
    @total.tap { @total = 0 }
  end
end
```
<!-- SPDX-SnippetEnd -->

Next, the signatures. Save this as `sig/till.rbs`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
class Till
  attr_reader total: Integer

  def initialize: (Integer float) -> void

  def pay: (Integer amount) -> Integer
end
```
<!-- SPDX-SnippetEnd -->

Commit both, so that we can see later what changed:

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

Now look at `pay` in each file. What may you give it, and what does it do then? The signature says that `amount` is an `Integer`, and not that it has to be positive. The comment says that it has to be positive, and not that a `Float` is wrong. Together they are the whole contract, and somebody who opens either file sees half of it.

## Say what moves

Conveyance asks what it needs to know:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init
```
<!-- SPDX-SnippetEnd -->

Answer `y` to the first question, and `markdown` to the second:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
Move the comments that RDoc documents, from lib/ to sig/? [y/n] y
RDoc hides what is between #-- and #++ in lib/, and not in sig/. Moved as written, that text is on RDoc's pages. Moved as markdown, it is in a page's source, and ri prints it.
As markdown, for pages that RDoc builds, or as written, for pages that YARD builds? markdown
conveyance: wrote .config/conveyance/config.kdl:
move { rdoc as=markdown }
```
<!-- SPDX-SnippetEnd -->

Our class has no text between `#--` and `#++`, so we can pass over that part. We say `markdown` because RDoc reads comments in signature files as Markdown. ([About Markdown and as written](../explanation/markdown-and-as-written.md) has the whole story, for later.)

The answers are now in a [settings file](../reference/settings.md), so we don't have to give them again.

## See what would move

`conveyance check` looks at the project and never changes a file, so you can run it as often as you like:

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
lib/till.rb:24: Till#empty has no declaration. Declare it in sig/till.rbs.
conveyance: changed no file: 1 of 5 doc comments can't move, and this version moves the others only once it can
```
<!-- SPDX-SnippetEnd -->

This isn't a mistake of yours. We left something out on purpose, and Conveyance found it. Read the first line from left to right: where the comment is, what it is about, what is wrong, and what to do. There are five doc comments, and four have a declaration to go to. The fifth is on `empty`, which we never declared.

Notice that Conveyance doesn't offer to move the other four. In this version, they wait until the fifth can move too. ([Why?](../explanation/whole-moves.md#why-one-comment-holds-up-the-others))

So let's declare `empty`. Change `sig/till.rbs` to this, with one method more at the end:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
class Till
  attr_reader total: Integer

  def initialize: (Integer float) -> void

  def pay: (Integer amount) -> Integer

  def empty: () -> Integer
end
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
lib/till.rb:1: Till -> sig/till.rbs:1
lib/till.rb:7: Till#total -> sig/till.rbs:2
lib/till.rb:10: Till.new -> sig/till.rbs:4
lib/till.rb:15: Till#pay -> sig/till.rbs:6
lib/till.rb:24: Till#empty -> sig/till.rbs:8
conveyance: 5 doc comments would move
```
<!-- SPDX-SnippetEnd -->

Now each comment has a line, with an arrow from where it is to where it would go. The comment on `initialize` goes by the name `Till.new`, since that is what callers type.

## Move the comments

Before you run the next command, guess: which comments will be left in `lib/till.rb`?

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
lib/till.rb:1: Till -> sig/till.rbs:1
lib/till.rb:7: Till#total -> sig/till.rbs:2
lib/till.rb:10: Till.new -> sig/till.rbs:4
lib/till.rb:15: Till#pay -> sig/till.rbs:6
lib/till.rb:24: Till#empty -> sig/till.rbs:8
conveyance: moved 5 doc comments
```
<!-- SPDX-SnippetEnd -->

Open `lib/till.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Till
  attr_reader :total

  def initialize(float)
    @total = float
  end

  def pay(amount)
    raise ArgumentError, "amount must be positive" unless amount.positive?

    # Nothing is added when the line above raises.
    @total += amount
  end

  def empty
    @total.tap { @total = 0 }
  end
end
```
<!-- SPDX-SnippetEnd -->

One comment is left, inside `pay`. It is about how the method works, for somebody who changes it, and it isn't part of what a caller may rely on. So it stays with the code.

Now open `sig/till.rbs`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
# A till that takes payments in cents.
#
#     till = Till.new(500)
#     till.pay(250)
#     till.total # => 750
class Till
  # The money in the till, in cents.
  attr_reader total: Integer

  # Opens a till with `float` cents in it.
  def initialize: (Integer float) -> void

  # Adds `amount` cents, and returns the new total. Raises ArgumentError
  # unless `amount` is positive.
  def pay: (Integer amount) -> Integer

  # Takes all the money out, and returns how much it was.
  def empty: () -> Integer
end
```
<!-- SPDX-SnippetEnd -->

This file is the contract now: what you give, what you get, and what happens. Look closely at the comment on `pay`. You wrote `+amount+`, and it says `` `amount` ``. That is the `markdown` that we chose: code has backticks in Markdown.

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
git commit --quiet --message "Move the doc comments onto the signatures"
```
<!-- SPDX-SnippetEnd -->

## Catch the next one

Habits are strong. Sooner or later, somebody writes a comment above a method in `lib/` again. Let's be that somebody, and add a method to `lib/till.rb`, right below `empty`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
class Till
  attr_reader :total

  def initialize(float)
    @total = float
  end

  def pay(amount)
    raise ArgumentError, "amount must be positive" unless amount.positive?

    # Nothing is added when the line above raises.
    @total += amount
  end

  def empty
    @total.tap { @total = 0 }
  end

  # Whether there is no money in the till.
  def empty?
    @total.zero?
  end
end
```
<!-- SPDX-SnippetEnd -->

Declare it in `sig/till.rbs`, on the line after `def empty: () -> Integer`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```rbs
  def empty?: () -> bool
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
lib/till.rb:19: Till#empty? -> sig/till.rbs:19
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
lib/till.rb:19: Till#empty? -> sig/till.rbs:19
conveyance: moved 1 doc comment
```
<!-- SPDX-SnippetEnd -->

## What you have done

You have a gem whose contract is in one file, and a check that keeps it there. You read a message, found what was missing, and fixed it, which is most of the work in a bigger project too.

To do the same in a project of your own, go on with [How to move a Ruby project's comments](../how-to/move-ruby-comments.md). If a step here didn't work, or you got stuck, ask on [the forum](https://forum.setdef.com/c/conveyance).
