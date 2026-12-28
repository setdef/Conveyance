# About moves that lose nothing

Conveyance rewrites files that people wrote with care. It could get that wrong in ways that nobody notices for months: a comment on the wrong method, or one that is in neither file. Most of how it behaves, including what annoys people about it, comes from preventing that.

## Why one comment holds up the others

A project may have 400 doc comments and one that can't move. Conveyance could move the 399, and mention the other. This version doesn't move any.

With all or nothing, a project has two states, and `conveyance check` can tell them apart. Nobody has to read a list to learn which contracts are where. And a run that failed has cost nothing: there is nothing to undo.

The price is a long list of messages in front of the first move of a big project, also when the 399 have nothing to do with the one. That is a good argument for the other way, which formatters take: when Prettier can't parse one of two files, it formats the other, reports the first, and fails. Conveyance could do the same without losing a comment, since one that can't move would stay where it is, and Git shows what a run changed. So a later 1.x release can move the comments that can move. The reference has [what stays the same](../reference/command.md#when-a-comment-cant-move) when it does.

In this version, [`--only`](../how-to/move-in-parts.md) is the way around a long list. It makes the run about fewer files, and among those the rule is the same. A project with comments in several languages counts as one project, so a problem in one language holds up the others too.

## Why it asks instead of guessing

Some comments could be read two ways. Is `# brakeman:ignore` an instruction for a program, or a sentence of the documentation? When two methods share one declaration, whose comment is it? When two headers declare a function, which of them do people read? Conveyance could go by what is likely, and would be right most of the time.

The trouble is with the other times. A directive that has moved to a signature file stops working, and nothing says so. A comment on the wrong declaration states a contract that nobody agreed to. A person can settle such a question in a few seconds, so Conveyance says which comment it is about and what the choices are, and waits.

## How it checks that nothing was lost

Conveyance doesn't work out by itself what a comment documents. It asks the tool that the project's readers rely on: RDoc for Ruby, TypeScript for JavaScript, and Doxygen for C and C++. Each has many rules for this, and a second set of rules would sooner or later disagree with the first.

Before it writes, it makes every change in memory. Then it compares what is documented under every name, in the project as it is and as it would be. A comment that ended up under another name, that the tool now drops, or that another comment had been hiding shows as a difference, and the move stops. For Ruby files, it also compares the code before and after, because some comments change how Ruby reads a file.

There is a limit to this. For Ruby comments that are [converted to Markdown](markdown-and-as-written.md), Conveyance compares the text and not how the page looks. A table or a nested list may look different than it did. For C and C++, it compares which comment is on which entry, and not the pages that your settings for Doxygen make of them. That is why it is worth looking at a few pages after the move.

## What happens when a run is cut short

A run writes the signature files first, and takes the comments out of the code after that. So a comment is in both places for a moment, and never in neither. Each file is written whole beside the old one and then put in its place, so there are no half-written files.

If you press Ctrl-C in the middle, some comments can be in both places. The next run finds that the declaration has the same comment already, and only takes the one in the code out. Finishing an interrupted move and running a finished one again are the same act, which is why running it again is always safe.

It also looks once more at each file right before it replaces it. If your editor saved the file in the meantime, the run stops and leaves your version alone.

## What it reads, and what it runs

Conveyance changes files only inside the project's folder, and stops at a link that leads out of it. It doesn't use the network. It parses your code and never runs it. This matters when you check a branch that a stranger sent: `conveyance check rdoc` and `conveyance check doxygen` run nothing from it. For C and C++, Conveyance starts the Doxygen that you installed, on [a copy of the code](the-copy-that-doxygen-reads.md), and never a program that is in the project's `Doxyfile`.

JavaScript has one exception. Conveyance starts Node.js with the project's TypeScript, the one in `node_modules`, since that is the one whose reading of the comments counts. If you wouldn't run `npx tsc` in a folder, don't run `conveyance check jsdoc` there either.
