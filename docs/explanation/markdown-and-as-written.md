# About Markdown and as written

When you set up a Ruby project, Conveyance asks how its comments should move: as Markdown, or as written? One way would be simpler. There are two because the two tools that build documentation for Ruby read signature files differently.

## Two readers of one file

RDoc has its own markup: `+float+` is code, `= Till` is a heading, and two spaces of indentation make a block of code. In a Ruby file, that is what RDoc expects, unless the project says otherwise. In an RBS file, it expects Markdown, always, and has no setting for it. The same comment, moved without a change, would show its plus signs on the page.

YARD reads a comment in an RBS file in the same markup as one in a Ruby file. If Conveyance changed the markup, YARD's pages would be the ones to break.

So the question is which tool builds your pages. If neither does, and people read the signature files themselves, Markdown is the better guess: they know it from elsewhere.

## Why converting isn't perfect

Most of RDoc's markup [has a counterpart in Markdown](../reference/ruby.md#as-markdown), and the page comes out the same. Some of it doesn't. RDoc has lists with letters, and its Markdown has none, so `a. one` becomes a paragraph that starts with `a.`. An item with a label can have several paragraphs in RDoc's markup, and only one in the Markdown that RDoc reads.

Conveyance could stop at each of these and ask. It takes the nearest form instead, because the words are all still there and only some of their shape is lost. The alternative is a project that can't move because of a list with letters.

Conveyance keeps your line breaks, although a page doesn't show them. People read signature files in an editor as well, and a paragraph joined into one line of 400 characters is no use there. It also keeps the diff of a move easy to read.

## Text that was hidden

RDoc leaves out what is between `#--` and `#++` in a Ruby file. People use that for notes to the next person: a question for the bank, a plan, sometimes something blunt. In a signature file, RDoc doesn't know those marks.

Neither form can fix that, and they differ in what a reader finds:

- **As written,** the note is on RDoc's pages like any other sentence.
- **As Markdown,** the note becomes an HTML comment. A browser doesn't show it, but it is in the source of the page, and `ri` prints it in the terminal.

This is the one case where a move can publish something. So Conveyance says how many comments it is about each time, even with `--quiet`. Whether a note may be read is a question only you can answer. If it is about how the code works, the best place for it is inside the method, as an ordinary comment.

## Changing your mind

A move goes one way. If you moved as Markdown and then switch to YARD, Conveyance doesn't turn the comments back, since it only moves comments that are in the code. Git can bring the old ones back, and then [the other form](../reference/command.md#--as) can move them. It is worth trying a single file in each form before you decide.
