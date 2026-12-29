# How Conveyance takes a language

A *language*, here, is a way to write code, doc comments, and signatures: Ruby with RDoc comments and RBS signatures is one, JavaScript with JSDoc comments and declaration files is another, and C and C++ with Doxygen comments and headers is a third. Conveyance divides in two: a core that is the same for every language, and an object for each language that reads and renders projects as that language's tools do.

## What each side answers

**The core decides whether a move may happen, and makes it.** It pairs each comment with a declaration, collects what stands in the way, compares the documentation before the move with the documentation after it, and writes the files. Users can rely on the same behavior in every language because one copy of the code gives it to them.

**A language answers three questions about some files.** Which doc comments and declarations are in them? What would taking some of those comments out of the implementation break? What does the documentation say when it is rendered from them? [`sig/conveyance/language.rbs`](https://github.com/setdef/Conveyance/blob/trunk/sig/conveyance/language.rbs) has the contract. The language gets the text of the files, not their paths on disk, so the core can ask what the documentation would say after a move that it hasn't written. A tool that reads only from the disk, as Doxygen does, gets copies in a folder that the language makes and removes.

The core chooses which comments the second question is about, so a language can't answer it while it reads. With `--only`, they are [some of those in the project](#how-a-move-goes).

A language asks the tools of that language. It doesn't answer from a syntax tree, which can't show which comment documents what, or what a reader sees.

## How a move goes

1. The language reads the project into comments and declarations. [A comment that documents two attributes is there once,](#one-comment-several-names) with both names.
2. The core gives each comment a declaration with its name. When several files have one, the comment goes to its *home*, the signature file that matches its file. A language can give a comment several homes, for a project that keeps signatures in several folders. Then the comment goes to one only when one of them alone declares its name. Then it chooses the comments that the run is about. `--only` can name either of a comment's two files, so this can't happen before a comment has a declaration, and reading less of the project would change what each comment documents. A comment that isn't chosen can still want the declaration of one that is, so the core looks for such clashes among all of them.
3. The core asks the language what taking the comments out would break, makes every edit in memory, then has the language render the files as they were and as they would be. If the text under any name differs, the move stops. The core also has the language read the files as they would be. A comment that turns up only then was hidden by the one that moves, and the user has to choose between them. Two that say the same make no difference to the documentation, so only this second reading finds them. It costs time only in a run that moves something.
4. Only then does the core write, signature files first. A run that stops leaves a comment in both places, never in neither.

A comment that is in both places already, with the same text, needs only to leave the implementation. That is how the next run finishes a move that stopped. To compare documentation then, the core renders the project without the copies on the declarations, since a tool prints both.

## One comment, several names

One line of code can define two attributes, and the comment above it is on both. **The comment moves whole or stays whole,** since it can't leave the implementation for one name alone. So the language gives a `Comment` once, with all its names, and `Decision` says what becomes of it. Everything that is about comments, such as how many moved, goes by decisions and moves.

**What depends on a name too is in a `Claim`,** the comment under one of its names. Two comments can claim one name, and two names one declaration, so clashes are among claims. A message is about a name as well, because that is what a person looks for. So a comment that can't move can have a line for each of its names.

**The language puts the names together,** because only it knows how its tool tells comments apart. RDoc has one object for a comment on several attributes. TypeScript has it again for each thing that it is on, and then where it stands in the file shows that it is one. Its line alone isn't enough in every language: in a C file, two comments can start on one line.

The other ways that were weighed:

- **A comment for each name.** That is how the tools answer, and it is simple as long as only names count. But every part of the core that is about comments then has to put them together again, and all it has for that is the line that they start on.
- **A list of names, each with the comment that is on it.** The comment would be there once, but without its names. Whatever is decided over all of them would start with a search through the list.
- **The core puts the names together as it takes what a language read.** That is one place too. But the core has only the line and the text to go by.
- **A comment made of one comment for each name.** Both would answer the same questions, and the text and the edit would still be there for each name.

## A run in several languages

**Each language gets a plan, and the run writes once.** `Planning` has every language read its files, then makes a `Plan` for each. `WholePlan` has them all, and with them the rule that a project moves whole or not at all: it changes a file only when no plan has a problem. What stops one language, such as a file that can't be parsed or a missing Node.js, doesn't keep the others from their turn, so one run lists everything that is wrong.

The languages never meet before that. A `Till` in Ruby and a `Till` in JavaScript are two names, though the core compares names by what they say, and a language gets only the files that it asked for.

The other ways that were weighed:

- **One language made of several,** so that a single plan has everything. The core would then pair a comment in one language with a declaration in another. To prevent that, the language would have to mark every name, comment, and declaration with where it came from, and deal the comments out again for each question. A missing Node.js would also hide what is wrong with the Ruby comments, since reading all of it is one step.
- **The whole work for each language in turn.** The first would have written its files when the second finds a problem.
- **A plan for each language, and then a writing for each.** Before it writes, Conveyance compares every file with what it read. For the second language, that would come after the first has written.

## What is left alone

A project's `leave` lists files and folders that no run changes. Every language gets it from the core, so it holds in each the same way.

**A file that is left alone isn't read,** so nothing in it can stop a run, also where the project is installed gems and all. No language sees its comments. A JavaScript file and its declaration file are read together or not at all, since comments go from one to the other alone.

**A signature file that is left alone is still read,** because a comment that only it declares has to stay without a problem, and nothing else says what it declares. One that the language can't read is passed over. Its declarations take no comment, and are taken out of what the language read before the core pairs anything.

**The settings of a documentation tool can leave out more.** `_Layout#narrow` gives the project as those settings have it, and only that language sees it so. Everything above holds for these files too. Since nobody listed them for Conveyance, a run also says how many of them have a doc comment. A quiet run doesn't look, since it takes another reading of the files.

**The trap:** the documentation that Conveyance compares before and after a move has nothing from an implementation file that is left alone. Where such a file has a comment on a method that a comment elsewhere is on too, nothing checks which of the two the pages print after the move.

The other ways that were weighed:

- **Read everything, and drop the comments afterwards.** The comparison would see every file. A file that no tool can read, such as a template among installed gems, would then stop every run, and the run would take as long as without `leave`.
- **Read every file that can be read, and pass over the others.** The pages would be compared more fully, but what a run checks would depend on which of the files happen to parse, and it would still parse them all.
- **Read no signature file that is left alone.** A comment that only such a file declares would have no declaration, which is a problem that its author can't solve.

## Why it divides here

The other ways to take a language that were weighed:

- **A plugin that other people write, in its language,** as [CrossLint](https://github.com/setdef/CrossLint) has. CrossLint runs open-ended checks that people write for their projects. No requirement asks for languages that people add to Conveyance, and a manifest and a protocol have to stay compatible once someone relies on them.
- **A mover for Ruby alone, divided when a second language comes.** Code that pairs, compares, and writes while it reads RDoc and RBS would have to be taken apart then, with its tests. Divided, the rules that hold in every language are tested with a made-up language of one-line comments, without RDoc, RBS, or a disk.
- **One parser for every language, such as Tree-sitter,** with a table of node names for each. A syntax tree doesn't say which comment documents which declaration, and it can't render documentation, so nothing could prove a move.

## What to know before you change it

- **The core never loads a language's tools.** A test loads the core alone and fails if RDoc, RBS, or Prism comes with it.
- **A language raises `FileError` for a file it can't read,** with the problems of every such file in one error. It returns a problem for a comment it can read but can't move. When that problem says why the comment has no one declaration to go to, the comment also has the name among its `explained` ones, so the core doesn't judge the declaration that it would have taken.
- **The words on the command line and in [the settings file](settings.md) choose the language and its form.** A *kind*, such as `rdoc`, is the name of one tool's reading of the comments, and it makes the language for the form that `as` or `--as` gives. A kind without forms gets none. The kind's layout recognizes the projects that have it and reads their files. The core passes the form on without knowing what it means.
- **A name is whatever the language makes it.** The core compares names and prints them. JavaScript's have the module in them, because two modules can export the same name.
- **Two languages can't change the same file.** Each plans its new text from what the file said, so the second would undo the first. No two kinds share files: a second reading of the comments in `.rb` files, such as YARD's, needs a rule for this first.
- **Only what a language raises while it reads is a problem among others.** What `_Kind#language` raises, such as for a missing form, is a mistake in the command line, and stops the run at once.
- **Adding a language takes a change to Conveyance and a release.** Nobody can add one for their project alone.
