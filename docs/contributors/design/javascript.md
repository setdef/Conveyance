# JavaScript

How JSDoc comments move from a project's `.js` files onto the declarations in the `.d.ts` files beside them. [How Conveyance takes a language](languages.md) covers what isn't about JavaScript. The behavior of TypeScript described here was seen by running TypeScript 4.9.5, 5.9.3, and 6.0.3.

## Who answers what

**TypeScript says what a comment documents, and what a file declares.** `lib/conveyance/javascript/reader.mjs` runs in Node.js with the project's TypeScript and lists what it finds in each file. It is a thin layer: TypeScript's answers go to Ruby as they are, and Ruby decides what moves.

**Names join the two files.** Nothing in TypeScript leads from something in a `.js` file to its declaration, so the reader starts at what each file exports and gives the same names on both sides: `Till`, `Till#pay` for what an instance has, `Till.open` for what a class or an object has. A name holds its module too, because two modules can export the same name.

**Conveyance reads each file as a program by itself, without the library and without following imports.** Then it needs nothing but the text of the files. Two scripts would otherwise share their global names. What an import leads to is never needed, since the comment is where the thing is declared.

**One Node.js answers every question of a run.** Starting it with TypeScript takes about 0.2 seconds on an Apple silicon Mac, and a move asks three times. It ends when its input does.

The other ways to ask TypeScript that were weighed:

- **A parser of JSDoc in Ruby.** TypeScript has many rules for which comment belongs to what. A comment behind other code on the same line belongs to nothing, for example. A second set of those rules would differ from the project's TypeScript.
- **TypeScript's language service,** which editors use. It answers about one place at a time, and needs the places first.
- **A TypeScript that Conveyance brings along.** Its reading of a comment could differ from the one that the project's editors and checks have.

## What stays in the `.js` file

- **A comment on something that the module doesn't export,** such as a helper function, a private member, or a variable in a function. It isn't part of the contract, and no declaration could take it.
- **A comment that declares a type,** with `@typedef`, `@callback`, or `@import`. TypeScript doesn't take it for the documentation of the code below it.
- **A comment about the file,** with a tag such as `@module` or `@file`. TypeScript finds it on the first thing in the file, but the person who wrote it didn't mean that.
- **A comment with only directives for tools,** and a license notice with a blank line below it.

## What stops a move

**Conveyance stops at every comment that TypeScript's check of the `.js` file can need,** in any project. TypeScript never uses a declaration file to check the `.js` file beside it, so a type that leaves is lost to the check. The reader has a list of the tags that the check passes over, and any other tag counts, so that a tag of a later TypeScript stops a move until someone has looked at it.

**A `@param` tag without a type counts when the file uses the function,** by a call or as a value. With such a tag, TypeScript takes the parameters for required, and reports a call with too few arguments or a callback that needs more than it gets. Without one, every parameter is optional. Other files get the parameters from the declaration file.

**A link has to lead somewhere in the declaration file too.** An editor resolves the names in `{@link Till}` where the comment is, so a name that only the `.js` file has would become plain text.

**A function with several declarations has no one place for its comment.** Only a person knows which of the overloads the text is about.

A comment in an SPDX snippet stops the move, where a Ruby comment takes the snippet's notice along.

Each of these is about one comment, so Conveyance finds them while it reads, and has nothing more to ask once it has chosen the comments that a run moves.

## What runs

Conveyance doesn't run a project's code, and the project's TypeScript is the one exception. It has to be inside the project, in `node_modules/typescript`.

- **Conveyance looks for Node.js itself,** in the absolute folders of `PATH`. The system would also look in the current folder for an empty entry, and on Windows always, so a project could bring a `node.exe`.
- **Node.js starts without the variables that begin with `NODE_` or `TS_`.** `NODE_OPTIONS` can have Node.js run another file first, and TypeScript 4.9 runs the file in `TS_ETW_MODULE_PATH`.

## Traps

- **When a comment leaves, the one above it takes its place.** TypeScript takes the last comment above something for its documentation. The comparison of the documentation finds this, and the move stops.
- **A doc comment is the next line to a tool.** `// @ts-expect-error` and `// eslint-disable-next-line` are about the line below them, so a comment that moves goes above them.
- **TypeScript ends a line at more characters than Conveyance does,** such as U+2028. The reader counts lines by newlines alone.
- **TypeScript takes a file without imports and exports for a script,** whose functions every file can use. Beside the declarations of a module, such a file exports nothing.
- **`file.symbol` and `node.symbol` aren't in TypeScript's published types.** The checker gives nothing for a CommonJS module, and nothing for a class without a name.

## What it doesn't do

- It doesn't move a comment on a parameter, such as `pay(/** How much. */ amount)`, and stops there.
- It doesn't look in folders whose names start with a dot.
- It doesn't find comments in what a function returns.
