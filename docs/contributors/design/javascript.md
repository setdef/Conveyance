# JavaScript

How JSDoc comments move from a project's `.js` files onto the declarations in the `.d.ts` files beside them. [How Conveyance takes a language](languages.md) covers what isn't about JavaScript. The behavior of TypeScript described here was seen by running TypeScript 4.9.5, 5.9.3, 6.0.3, and 7.1.2.

## Who answers what

**TypeScript says what a comment documents, and what a file declares.** `lib/conveyance/javascript/reader.mjs` runs in Node.js with the project's TypeScript and lists what it finds in each file. It is a thin layer: TypeScript's answers go to Ruby as they are, and Ruby decides what moves.

**Names join the two files.** Nothing in TypeScript leads from something in a `.js` file to its declaration, so the reader starts at what each file exports and gives the same names on both sides: `Till`, `Till#pay` for what an instance has, `Till.open` for what a class or an object has. A name holds its module too, because two modules can export the same name.

**Conveyance reads each file as a program by itself, without the library and without following imports.** Then it needs nothing but the text of the files. Two scripts would otherwise share their global names. What an import leads to is never needed, since the comment is where the thing is declared.

**One Node.js answers every question of a run.** Starting it with TypeScript takes about 0.2 seconds on an Apple silicon Mac, and a move asks three times. It ends when its input does.

**One reader asks every version of TypeScript,** so a project gets the same moves and messages from TypeScript 6 and 7. TypeScript up to 6 is a JavaScript library. TypeScript 7 is a program that its JavaScript API starts and sends questions to. `library.mjs` and `native.mjs` each give the reader one object with the same questions, and nothing else knows which version answers. The syntax trees of the two are alike enough that the reader goes through either one itself.

**The reader follows assignments itself.** TypeScript up to 6 takes `Till.prototype.open = function () {}` and `shop.tills.count = 1` for declarations. TypeScript 7 reads only some of these forms, since its authors [left out what few projects use](https://github.com/microsoft/TypeScript/blob/v7.1.2/tsc/CHANGES.md#javascript-support). The comments in them would stay without a message. `assigned.mjs` finds them for every version, by the names that TypeScript resolves.

**An exported value can be made away from its name,** as in `export const till = makeTill()`. `made.mjs` goes from the name to each place in the code that the value can come from: what a function returns, what a later line assigns, both sides of a choice, and parts of objects and arrays. What the value has is what those places have. The reader follows the code, and asks TypeScript only which declaration a name leads to, so a value has the same places with each version.

**A name can be a weaker lead than one that the module exports.** `Lead` has the rule for which names count:

- In `export const parts = { Till }`, the object has a class that has a name already. Modules export such objects for their tools, so a comment on a method of `Till` moves when the declaration file has `typeof Till` there, and is no problem when nothing declares it.
- In `export const till = wrap({ open() {} })`, `wrap` is in another file, and Conveyance can only guess that it passes on what it gets. The guess counts when the names match and nothing keeps the comment from moving, so it can't stop a run by itself.

The other ways to find what an exported value has that were weighed:

- **The type that TypeScript infers for the name.** The type of one of two classes has only what both have, so the other comments would stay without a message. TypeScript 6.0 also overflows its stack on the types of some valid files.
- **A problem for each comment that could be about such a value.** It would stop at what nobody expects in a declaration file, such as a method of `Till` above that is only for tests.
- **Follow no name in an object.** The comments on what the declaration file declares through `typeof Till` would stay without a message.

**In the declaration file, TypeScript works out what a type has.** People write the type of a value in many ways: `Till | null`, `Readonly<Till>`, `InstanceType<typeof Till>`, or an alias of one of these. The reader asks for each member of a union, since TypeScript gives a union only what all of its members have, and for what a constructor makes. `utilities.mjs` has the types of TypeScript's library that people write around others, since the reader leaves out the library. A type from another file, or from the rest of the library, looks like `any` to the reader. The comment then stops the move, and `Elsewhere` has the message, since "Declare it in `till.d.ts`" would ask for a second declaration of what the type has already.

The other ways to read such a type that were weighed:

- **TypeScript's whole library.** It takes longer to read than most projects, and each file is a program by itself.
- **Follow the import.** The comment could then go to a declaration file that isn't beside the `.js` file. That can be a file of another package.
- **Let the comment stay without a message** when the type is from another file. A person would take the check's word that every comment is on its declaration.

**What an exported instance has comes from two places.** The reader asks for the type of `new Till()`, which has what `Till` inherits. With TypeScript 7.1, that type lacks some of what the file gives the instances by assignment or with `Object.defineProperty`, so the reader also takes what it found for `Till` itself.

The other ways to ask TypeScript that were weighed:

- **A parser of JSDoc in Ruby.** TypeScript has many rules for which comment belongs to what. A comment behind other code on the same line belongs to nothing, for example. A second set of those rules would differ from the project's TypeScript.
- **TypeScript's language service,** which editors use. It answers about one place at a time, and needs the places first.
- **A TypeScript that Conveyance brings along,** also for the projects that have version 7. Its reading of a comment could differ from the one that the project's editors and checks have.
- **A reader for each API.** Each rule about names would be there twice, and the two could come to differ.
- **TypeScript 7.0's API.** It is another one than 7.1's, can't make a program from a list of files, and doesn't say which names a file knows.

## What stays in the `.js` file

- **A comment on something that the module doesn't export,** such as a helper function, a private member, or a variable in a function. It isn't part of the contract, and no declaration could take it.
- **A comment that declares a type,** with `@typedef`, `@callback`, or `@import`. TypeScript doesn't take it for the documentation of the code below it.
- **A comment that has only types,** such as `/** @extends {Setting<number>} */`. It is there for TypeScript's check of the file, and the declaration has types already. Text anywhere in it, also after a type, makes it documentation, and so does a tag that means something alone, such as `@deprecated`.
- **A comment about the file,** with a tag such as `@module` or `@file`. TypeScript finds it on the first thing in the file, but the person who wrote it didn't mean that.
- **A comment with only directives for tools,** and a license notice with a blank line below it.

## What stops a move

**Where TypeScript checks the `.js` file, Conveyance stops at every comment with text that also has something the check can need.** TypeScript never uses a declaration file to check the `.js` file beside it, so a type that leaves is lost to the check. The reader has a list of the tags that the check passes over, and any other tag counts, so that a tag of a later TypeScript stops a move until someone has looked at it. Where TypeScript doesn't check the file, such a comment moves like any other.

**A `@param` tag without a type counts when the file uses the function,** by a call, as a value, or as part of something else, such as an instance that it passes on or a class that implements an interface. With such a tag, TypeScript up to 6 takes the parameters for required. It then reports a call with too few arguments, and a use where a type has fewer parameters. Without one, every parameter is optional. `uses.mjs` finds the uses by name and never asks which types are compared, so it finds more than TypeScript reports. Other files get the parameters from the declaration file.

**A link has to lead somewhere in the declaration file too.** An editor resolves the names in `{@link Till}` where the comment is, so a name that only the `.js` file has would become plain text. To TypeScript, a link also uses the name, so where the settings have `noUnusedLocals`, an import that only a link uses would be reported once the comment has left.

**A function with several declarations has no one place for its comment.** Only a person knows which of the overloads the text is about.

A comment in an SPDX snippet stops the move, where a Ruby comment takes the snippet's notice along.

Each of these is about one comment, so Conveyance finds them while it reads, and has nothing more to ask once it has chosen the comments that a run moves.

## Which files TypeScript checks

`checking.mjs` finds out before the reader goes through the files. A `@ts-check` or `@ts-nocheck` comment at the top of a file counts first. Then any one of these is enough:

- **A settings file whose `checkJs` is on and which covers the file.** Projects keep these under many names and in many folders, such as `.config/jsconfig.scripts.json`, and give them to `tsc` by path. So Conveyance reads every JSON file with `jsconfig` or `tsconfig` in its name, except in `node_modules` and in a folder that is a project by itself.
- **A script in `package.json` with `--checkJs`.**

**The project's TypeScript reads the settings,** with what they extend, and says which files they cover. It lists only the files of the run, so no pattern in the settings leads out of the project. 
**Settings that Conveyance can't read count for every file,** since to stop at a comment is safer than to lose its types. These are settings that extend a file outside the project, and any settings file in a folder above, as at the root of a repository with many packages. Conveyance looks only at the names there, and stops at the top of a Git repository: a worktree or a submodule inside another repository isn't one of its packages. They don't count where a settings file in the project has `"checkJs": false`, for the files in its folder and below. It needn't cover them, since a `tsconfig.json` without `allowJs` doesn't cover `.js` files.

The other ways to treat settings above the project that were weighed:

- **Read them.** Conveyance reads only inside the project, except for the project's TypeScript.
- **Pass over them.** The move would take types that the check uses, and nobody would hear of it.
- **Let any settings file in the project that covers a file decide.** An editor goes by the nearest one, but `tsc` at the root of the repository can check the file all the same.

Conveyance doesn't see a check that is set up elsewhere, such as in an editor's settings, a makefile, a script in the `package.json` of a folder above, or a folder beside the project.

## What runs

Conveyance doesn't run a project's code, and the project's TypeScript is the one exception. It gets the text of each file and of the project's settings, and reads none from the disk.

Conveyance takes the nearest TypeScript, in the project's folder or in one above it, as Node.js would, since that is the one that the project's editor and scripts use:

- **In a `node_modules` folder.** npm and Yarn put it at the root of a repository with many packages, and pnpm puts a link there. The link can lead out of the project, and Conveyance follows it anywhere, since a project could as well bring any program in its `node_modules` folder. TypeScript 7 looks for its program itself: a package such as `@typescript/typescript-linux-x64`, in a `node_modules` folder beside it or above.
- **In Yarn's Plug'n'Play.** Conveyance reads the table of packages that Yarn writes into `.pnp.cjs`, or into `.pnp.data.json` beside it, by [Yarn's specification](https://yarnpkg.com/appendix/pnp-spec), and never runs the file. The specification covers the table and not how it is written into `.pnp.cjs`. There, Conveyance looks for it after the words that [Yarn's reader in Rust](https://github.com/yarnpkg/pnp-rs) looks for, but takes only the spacing that Yarn writes, with the line ends of any system. TypeScript up to 6 is in a zip file, from which Conveyance hands its one large file to Node.js as text. Yarn puts TypeScript 7 in two folders on the disk that don't lead to each other, so Conveyance tells it where its program is.

The other ways to use Plug'n'Play that were weighed:

- **Run `.pnp.cjs`,** as Node.js does with `--require`, or have Yarn start Node.js. The first is a file of the project, and so is the Yarn that a project can bring.
- **Ask for `yarn unplug typescript`,** which puts TypeScript in a folder. Every project with TypeScript up to 6 would have to change its `package.json` first.
- **A reader of zip files in this repository.** rubyzip is maintained and tested, and is in Ruby alone.
- **Write the library to a temporary folder.** Conveyance writes only inside the project.

These rules keep other programs from running:

- **What is above the project counts only when it is the administrator's, the project owner's, or that of the person who runs Conveyance.** Anyone can make a `node_modules` folder in a folder such as `/tmp`, and what is in it would run as somebody else. On Windows, where every user can add folders to the root of a drive, Conveyance passes over one there. TypeScript 7 has [the same two rules](https://github.com/microsoft/TypeScript/blob/v7.1.2/packages/typescript/lib/getExePath.js) for its program.
- **Conveyance looks for Node.js itself,** in the absolute folders of `PATH`. The system would also look in the current folder for an empty entry, and on Windows always, so a project could bring a `node.exe`.
- **Node.js starts without the variables that begin with `NODE_` or `TS_`.** `NODE_OPTIONS` can have Node.js run another file first, and TypeScript 4.9 runs the file in `TS_ETW_MODULE_PATH`.

## Traps

- **A declaration can be that of two things,** such as two objects with one interface. So the documentation that Conveyance compares has an entry for each name that the `.js` file has, documented or not.
- **When a comment leaves, the one above it takes its place.** TypeScript takes the last comment above something for its documentation. The comparison of the documentation finds this, and the move stops.
- **TypeScript passes over an `.mjs` file with a `.d.mts` file beside it** when settings cover the folder and don't list the file or its ending. The same goes for `.cjs`, and not for `.js` and `.jsx`.
- **A doc comment is the next line to a tool.** `// @ts-expect-error` and `// eslint-disable-next-line` are about the line below them, so a comment that moves goes above them.
- **TypeScript ends a line at more characters than Conveyance does,** such as U+2028. The reader counts lines by newlines alone.
- **TypeScript takes a file without imports and exports for a script,** whose functions every file can use. Beside the declarations of a module, such a file exports nothing.
- **TypeScript up to 6 can have two symbols for one function,** once it has looked at an assignment to the function's prototype. So `assigned.mjs` keeps what a function gets by the function's first declaration.
- **An export can have itself,** as in `shop.default = shop`, and so can a type. The reader doesn't visit a node again while it visits what the node has, and visits none more than 10 times under one export, since a type such as `Box<Box<T>>` in `Box<T>` has no end.
- **Two classes can have a method of one name,** and in `export const kept: Till | Safe` both are `kept.open`. A `Name` has the class with it, so the two are apart when the classes have the same names in both files.
- **Two things can have one class,** such as `cash` and `card` in one object, and the two files can have them in another order. So the reader visits what the class has under both names.
- **`file.symbol` and `node.symbol` aren't in the published types of TypeScript up to 6.** The checker gives nothing for a CommonJS module, and nothing for a class without a name.
- **Each question to TypeScript 7 is a trip to its program and back.** What needs hundreds of answers, such as which functions a file uses, goes in one batch. What it knows of a file stays in its memory until the reader lets go of it, and every later file takes longer until then.
- **TypeScript 7 makes nodes that aren't in the text,** such as a method from an `@overload` tag, or a cast from `@type`. The reader leaves out the first and looks through the second.
- **TypeScript 7 gives the range of a comment with what is in front of it,** and gives the exports of a file in another order.

## What it doesn't do

- It doesn't find TypeScript in the `.pnp.cjs` that pnpm writes, which has another table than Yarn's.
- It doesn't move a comment on a parameter, such as `pay(/** How much. */ amount)`, and stops there.
- It doesn't look in folders whose names start with a dot.
- It doesn't find comments in what an exported function returns, or on the elements of an exported array.
- It doesn't follow a value through a loop, a destructuring assignment, a promise that a variable has, a static method that a class inherits, or a class that is a parameter. The comments on what such a value has stay, without a message.
- It doesn't find the comment on a method of a base class for an exported instance whose class overrides the method without a comment, though TypeScript shows it there. When an instance of the base class is exported too, and the two share a declaration, the run stops.
- It doesn't make up for every difference between versions. In a comment whose lines have no `*`, TypeScript 7 finds only the first of two `@typedef` tags, so a link to the second is text there.
