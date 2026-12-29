# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] - 2026-12-29

### Added

- On a computer that there is no build for, such as a Mac with an Intel processor, `gem install conveyance` and `bundle install` stop, say that Conveyance has no build for it, and print the command that lists the platforms it has builds for.

### Changed

- When you run `conveyance` without a command, also with `--quiet`, a line below the short help says that no command was given, and that no file changed. So the log of a CI job that lacks its `check` ends with why the job failed. The exit status is 2, as before.

### Fixed

- `conveyance` from npm exits with 127 when the package for your computer isn't installed or there is none, and with 126 when it can't start the app for another reason. It used to exit with 1, so a CI job reported that comments would move. The command of the gem exits with the same two statuses.
- `conveyance move doxygen` keeps the backslashes in the values in your `Doxyfile`, as Doxygen does. An alias such as `"part=\defgroup"`, in quotes and with one backslash, counts as its command, so a comment with `@part` stays where it is. It used to move onto the code below. An alias with two backslashes, such as `"part=\\defgroup"`, is text to Doxygen, so a comment with it now moves. A value in `PREDEFINED` with a backslash is left out, as the same value without quotes already was. In a comment too, a command behind three backslashes counts as one, as it does to Doxygen.

## [1.0.0] - 2026-12-29

### Changed

- From this release on, a change that breaks something that the documentation promises raises the major version. Your settings file and your commands from 0.2.19 work as they are. If your `Gemfile` or `package.json` limits Conveyance to a range such as `~> 0.2.8` or `^0.2.8`, change that to get this release.
- Every 1.x release promises this when a comment can't move: `conveyance move` and `conveyance check` exit with 2, and say which comments can't move, why, and what to do. With `--quiet`, `move` says at least that some can't. `check` and `move --dry-run` don't change any file. No comment is lost, none goes onto something that it isn't about, and the code stays the same.
- A minor release can change what happens to the other comments when one can't move. This release moves none of them, and doesn't list the moves that could be made. How many lines `move --quiet` prints then can change too. To move all of the comments or none with any 1.x release, run `conveyance check` first, and don't run `conveyance move` when it exits with 2.
- A minor release can move comments that this one leaves where they are, or leave some alone that this one moves, as when it learns to read more of what people write. So `conveyance check` can fail after an update in a project where it passed before.
- `conveyance move doxygen` moves a doc comment with `\fn`, `\var`, `\property`, or `\namespace`, or with `\overload` and a function behind it, when Doxygen takes that for the thing right below the comment. The comment moves as it is written. It used to stay without a message, so `conveyance check doxygen` can now find moves and problems in a project where it passed. A comment whose command names something else stays.
- In a C or C++ header, a comment with one of these commands counts as the one on the declaration right below it. When the source file has a different comment, the move stops. It used to put that above the declaration as a second one.

### Fixed

- `conveyance move doxygen` leaves out only what `EXCLUDE` or `EXCLUDE_PATTERNS` lists in your `Doxyfile`. With 0.2.19, source files that `INPUT`, `RECURSIVE`, and `FILE_PATTERNS` don't reach stayed as they were when these settings reached others. With `INPUT = include examples`, no comment in `src/` moved, and `conveyance check` passed. Now those comments move, so the check can fail until you run `conveyance move`.
- A file in an excluded folder is left out also when `INPUT` lists it by its name.
- After a line about files that are left out, a run with nothing else to move ends with `conveyance: no other doc comment has to move`. It used to say that every other doc comment is on its declaration, which isn't true of one whose header is excluded.

## [0.2.19] - 2026-12-29

### Changed

- `conveyance move doxygen` leaves alone the files that are left out in your `Doxyfile`: what `EXCLUDE` and `EXCLUDE_PATTERNS` list, and the source files that `INPUT`, `RECURSIVE`, and `FILE_PATTERNS` don't reach. When these reach none of your source files, as in a project whose pages come from the headers alone, the comments in the source files still move. So do comments whose header is only missing from `INPUT`. A value that a build fills in, such as `@CMAKE_SOURCE_DIR@/lib`, leaves nothing out. You no longer have to list the same folders under `leave`.
- When files with doc comments are left out like this, `move`, `check`, and `move --dry-run` say how many, as in `conveyance: 3 files with doc comments stay as they are, since they're left out in Doxyfile`. `--quiet` leaves the line out, and exit statuses stay the same.
- Conveyance no longer promises that a project's comments move together or not at all. This release still moves none when one can't move, and a later release can move those that can. To move all of the comments or none, run `conveyance check` first, and don't run `conveyance move` when it exits with 2.
- When a comment can't move, the last line of a run says when this version moves the others, as in `conveyance: changed no file: 1 of 2 doc comments can't move, and this version moves the others only once it can`. It says `can't move` where it said `can't be placed`, and when none of the comments can move, it says only how many can't. A last line that counts problems ends with `and this version moves doc comments only once every problem is solved`.

### Fixed

- `conveyance move doxygen` reads the settings in a `Doxyfile` as Doxygen does in three more cases: a switch that is on with `TRUE`, `1`, or `ALL`, values with commas between them, and a comment that ends in `\`, which used to hide the line below it.

## [0.2.18] - 2026-12-28

### Fixed

- `conveyance move doxygen` moves the doc comment on a C++ function or constant onto its declaration when a `using`, such as `using Till::pay;`, takes it over elsewhere. The comment used to go onto the `using`, to stop the move, or to stay in the source file without a message. A comment on a `using` in a source file stays there, and no longer stops the move.
- A comment on a method of a class template moves when the source file has a special version of the template, such as `template <> class Drawer<int>`. With Doxygen 1.13.2 and later, it used to stay without a message.
- A doc comment on the definition of a macro called `static_assert`, such as `#define static_assert _Static_assert`, stays without a message. It used to stop `conveyance move doxygen` as one on an assertion.

## [0.2.17] - 2026-12-28

### Fixed

- `conveyance move doxygen` moves the doc comment on a C++ method onto the declaration of that method when a class overrides it. The comment used to go for the declaration of the override, and the move then stopped with the message that the method would read differently in the documentation.

## [0.2.16] - 2026-12-28

### Fixed

- A C or C++ header under `leave` with a `{` that no `}` closes, as when a macro stands for the `}`, no longer stops `conveyance move doxygen`. Nothing that it declares takes a comment, and a comment in a source file that belongs to it stays there without a message.
- `conveyance move doxygen` never moves a doc comment on a `static_assert`, an `extern "C" {`, a `;` by itself, the `}` of a block, another name for a namespace, or the import of a module. Doxygen puts such a comment on the next function, and Conveyance used to move it there, or to ask for one of the two comments when that function has another. Now a comment on a `;` or a `}` stays, and the message about any other says that Doxygen documents nothing with the code. In a header, such a comment doesn't count as one on the declaration below it.
- A doc comment on a parameter of a C function in the old style, as in `int add(a, b) /** The first. */ int a; int b; { … }`, stops `conveyance move doxygen` with the message about a comment on a parameter. Such a comment used to move onto the function.
- For a macro with several arguments, such as `SHOP_HANDLER(erase, 2)`, the message of `conveyance move doxygen` suggests a `PREDEFINED` that works with Doxygen 1.9.1 too, which Ubuntu 22.04 and RHEL 9 have: `SHOP_HANDLER(x, y)=void x(void)`. That version doesn't expand a macro with `...` behind a name.

## [0.2.15] - 2026-12-28

### Fixed

- `conveyance move doxygen` moves a doc comment that stands below the call of a macro without a semicolon, such as `module_init(till_start)`, or below `ALIGNED(4) static int till;` in a `.c` file. Such a comment used to stop the move with a message about the macro, also when it was on a `static` function. Where Conveyance can't tell whether the call goes on below the comment, the message has the line of the call, and what to write.
- `conveyance move doxygen` moves the comment on a template whose parameter has another name in the header, such as `Node` for `DocNode`. The message used to say that the function has no declaration.
- The messages of `conveyance move doxygen` about declarations say more of what people need. When a macro such as `UNUSED` among the parameters keeps a function and its declaration apart, the message has the macro and what to write in `PREDEFINED`. When the header has another function with the same name, it says where to declare this one. When no header has the name of the source file, it says that the header would be a new one. For a macro that makes something, it has what to write when only that file uses the result.

## [0.2.14] - 2026-12-28

### Fixed

- In C, C++, and JavaScript projects, Conveyance passes over `node_modules`, `vcpkg_installed`, `vendor/bundle`, a folder of vcpkg's, which has `.vcpkg-root` in it, and an unpacked app of Conveyance's. `conveyance move doxygen` used to move the comments of installed packages, and to report problems about them.

## [0.2.13] - 2026-12-28

### Fixed

- When a declaration has one doc comment in front and another behind it, the message about a third in the source file says that it is different. With the same words in the two, it used to say that the documentation would read differently.
- `conveyance move doxygen` leaves a doc comment on a unit test where it is, without a message, for GoogleTest, Catch2, doctest, Boost.Test, Check, CppUTest, and Unity. One such comment used to keep every other comment in the project from moving.
- For a comment on a macro with a body behind it, the message suggests a `PREDEFINED` that works: `SHOP_HANDLER(x)=void x(void)`. With the `int x` that it had, the next run said something else about the same code.
- The last line of `conveyance check doxygen` counts every comment that can't be placed. It used to leave out those on a macro, on a parameter, on code that Doxygen documents nothing with, and in a branch of an `#if` that is another way to write part of a declaration.
- `conveyance move doxygen` leaves a row of slashes with a title, such as `//////////// Payments ////////////`, where it is. With five or more slashes at its start, such a row used to move onto the declaration below it, or stop the move.
- `conveyance move doxygen` leaves a doc comment that stands above an `#include` where it is, in a source file or a header, since it is about the file. Such a comment at the top of a file used to move onto the first function or namespace below, or to stop the move with a message to keep one of two comments there.

## [0.2.12] - 2026-12-28

### Fixed

- When no header declares a C++ function, `conveyance move doxygen` says so, also when some class has a method or an operator of the same name. The message used to say that the function is declared where the class has that one.

## [0.2.11] - 2026-12-28

### Fixed

- `conveyance move doxygen` leaves the comments on the values of an array where they are. With Doxygen 1.18.0, each used to stop the move with a message to keep one of two comments on the array. A comment in the body of a type that a source file defines stays too when another source file has a type with the same name.
- When the `doxygen` on your `PATH` fails for `--version` or doesn't print one, the message says so and has what the program prints, such as the reason of a shim of mise's or asdf's. It used to call the program Doxygen 0, and to say to install a newer one.
- `conveyance move doxygen` stops at a doc comment in a branch of an `#if` that is another way to write part of a declaration, such as one of two return types, and says what to do. Such a comment used to stay without a message.

## [0.2.10] - 2026-12-27

### Added

- `conveyance move doxygen` moves the Doxygen comments in a C or C++ project's source files onto the declarations in its headers. Each goes as it is written, onto the declaration that Doxygen takes it to document, in the header that belongs to the source file or in the only one that declares it. The comments in every branch of an `#if` move. `check`, `init`, `--only`, `leave`, and the settings file, with `move { doxygen }`, work as they do for the other kinds. It needs Doxygen 1.9.1 or later on your `PATH`, and you don't have to build the project first. Conveyance reads `PREDEFINED` and the other settings about reading code from the project's `Doxyfile`, and doesn't run any program that the file names.

## [0.2.9] - 2026-12-27

### Changed

- The help says what it left out or said unclearly: which files `jsdoc` is about, what a run does when a comment can't move, that `--only` takes every word after it and which problems outside its paths still stop a run, and what `-q`, `--no-input`, and `-C` do.

## [0.2.8] - 2026-12-27

### Added

- Install Conveyance from RubyGems.org, with `gem install conveyance` or `bundle add conveyance --group development`, or from npm as `@setdef/conveyance`, with npm, pnpm, or Yarn. `npx @setdef/conveyance` runs it without an install.

### Fixed

- `gem install conveyance` gives a command that runs on Linux with glibc with RubyGems 3.2 up to 3.3.20, such as those of Debian 12, Ubuntu 22.04, and AlmaLinux 9. With 0.2.7, they installed the gem for musl, whose command can't start.

## [0.2.7] - 2026-12-27

### Fixed

- `conveyance move jsdoc` moves the comments on what an exported value has when the file makes the value away from its name: in a function, as in `export const till = makeTill()`, on a later line, as one of two, as in `open ? new Till() : null`, or in another variable or object. This includes the methods of a class that a compiler wrote as a function, as in `var Till = (function () { ... }())`. Those comments used to stay in the `.js` file, and `conveyance check jsdoc` said that every doc comment was on its declaration. That check can now fail for a project that passed it, and a comment on something that the declaration file doesn't declare stops the move.
- `conveyance move jsdoc` finds what a value has through every type that the declaration file can give it, such as `Till | null`, `Till | Safe`, `Readonly<Till>`, `InstanceType<typeof Till>`, or an alias or a generic type of the file. With `export const till = new Till()`, some of these stopped the move with a message to declare what was declared already.
- When the type of a value is from another file, the message about a comment on what the value has says so, and says to move the comment there by hand or to start it with `/*`. It used to say to declare it in the declaration file beside the `.js` file.
- The comments on the methods of a class move when an exported object has the class, as in `export const parts = { Till }`, and the declaration file has `typeof Till` there. The comments in what a function from another file gets, as in `export const till = wrap({ open() {} })`, move when the declaration file declares `till.open` without another comment. Neither stops a run when nothing declares them.
- The comment on a constant no longer goes onto a property that has the constant as its value, as in `this.rate = RATE` in an exported class. To TypeScript, it is only about the constant.
- A comment on the constructor of a class that the file doesn't export, or on one of its parameters, no longer stops the move when the file exports an instance of the class.

## [0.2.6] - 2026-12-27

### Added

- In the settings file, `leave` lists files and folders to leave alone, from the project's root, such as `leave "lib/shop/vendor" "sig/generated"`: code that the project doesn't maintain or hasn't come to, and signature files that a tool writes again. Comments in them stay, no comment goes onto a declaration in them, and `move` and `check` report no problem about them. A comment that only such a file declares stays too, and so does one without a declaration whose signature file is left alone. A `*` or a `[` in a name is that character, not a pattern, and a path that isn't there is fine.
- One run moves both the RDoc comments and the JSDoc comments of a project. Its settings list both, as in `move { rdoc as=markdown; jsdoc; }`, or the command line gives both: `conveyance move rdoc jsdoc --as rdoc=markdown`. With more than one kind there, `--as` takes the kind too. The moves are in one sorted list, and a problem in either language keeps the run from changing any file. `conveyance check rdoc` still checks the Ruby comments alone, without Node.js.
- `conveyance init` writes settings for both, from `conveyance init rdoc jsdoc --as rdoc=markdown` or from its questions. In a folder that has `lib/`, `sig/`, and `package.json`, it asks about each. It used to stop asking at the first yes.

### Changed

- A message about a folder that `from` or `to` gives says that it is from the settings, such as `.config/conveyance/config.kdl: from has code: No such file or directory. Fix that.` It used to start with the folder.
- On a terminal, without `-q`, `conveyance move` and `conveyance check` say what they are doing from the start, such as `conveyance: reading the project`, before they load what reads Ruby. They used to say it only when a run took more than a second.
- A message about a word in the wrong place in the settings file says how to write it. For `move rdoc as=markdown`, it says to write `move { rdoc as=markdown }` or `move { rdoc as=written }`.
- The summary of `conveyance check` and `conveyance move --dry-run` says how many doc comments would move, such as `conveyance: 2 doc comments would move`, and has no command to copy.
- When Node.js or TypeScript is missing, `move` and `check` also end with the summary that other problems have, such as `conveyance: changed no file: 1 problem`. `-q` leaves it out.

### Fixed

- `gem install` of the gem for macOS or Windows works in the folder that has the file. It stopped there with `Unable to find spec`.
- An app has the license and copyright notices of the gems and the Rust libraries in it, such as `regex` and `tera`, which releases up to 0.2.5 lack. They are in `notices/LICENSE-DEPENDENCIES.txt` in its `app` folder, which also says where to find those of Ruby and of Rust's standard library.
- The notices of an app, in its `notices` folder, list copyright lines that releases up to 0.2.5 lack, for Ruby and the libraries in it, such as OpenSSL, libffi, and Rust's standard library.
- A move that was interrupted, or that leaves out some files with `--only`, can be finished when a class has comments in several files. The next run used to stop with a message that the class would read differently.
- Standard error has no warnings from RDoc, such as the one about a `:call-seq:` without a blank line after it. They were lines in another form than Conveyance's, which an editor or a script could take for its problems.
- With `--as=markdown`, the last label of a labeled list stays when it has no text and something else is right below it, such as a list with bullets. RDoc leaves such a label out of its page, and it used to be in neither file after the move.
- With `--as=markdown`, a comment that has the same directive of RDoc's twice, such as two `:call-seq:` blocks or two `:category:` lines, keeps the text of both. That of the first used to be in neither file after the move.
- The move stops when two files define a constant and both have the same comment on it, or when an attribute and a method of one name do, and the message says where both comments are. One of the two used to move, and a second run moved the other.
- With `--as=markdown`, a line of seven or more equals signs, such as `# ==========`, no longer ends the run in a report of a fault. A line of only equals signs becomes a rule, and a heading below the sixth level becomes one of the sixth.
- With `--as=markdown`, a letter with a period at the start of a line stays, such as the initials in `R. E. Tarjan`. RDoc takes it for the mark of a list, and Conveyance used to write a number in its place, so the letter was in neither file after the move. The items of a list with letters are now paragraphs that start with their letters.

## [0.2.5] - 2026-12-27

### Added

- In the settings file, `rdoc` takes `from` and `to`, the folders of a project's code and of its signatures, such as `from "app" "lib"`. Without them, they are `lib` and `sig`. A comment goes to the signature file at the same path in a folder of `to` as its file has in a folder of `from`, such as from `app/models/order.rb` to `sig/models/order.rbs`.
- `conveyance move jsdoc` and `conveyance check jsdoc` find TypeScript in a `node_modules` folder above the project too, as at the root of a repository with many packages, and where a link leads out of the project, as pnpm's do. They used to refuse both. A folder above the project that belongs to another user doesn't count.
- `conveyance move jsdoc` and `conveyance check jsdoc` work in a project that Yarn installs with Plug'n'Play. Conveyance finds TypeScript in the table of packages that Yarn writes, without running `.pnp.cjs`. For TypeScript 7 that Yarn keeps in a zip file, the message says to run `yarn unplug --all typescript`. With the Plug'n'Play of pnpm, the message says to use a `node_modules` folder instead.
- Each release has a gem for macOS on Apple silicon, Windows on x64, and Linux on x64 with glibc or musl. `gem install ./conveyance-<version>-<platform>.gem` installs the app, which has its own Ruby, so nothing is compiled. On Windows, the batch file that RubyGems puts in front of the command changes some characters in an argument, among them `&`, `|`, `<`, `>`, `^`, `%`, and quotes. Git Bash runs the command without that file, and passes them as typed.

### Changed

- A `jsconfig.json` or `tsconfig.json` in a folder above the project, up to the top of its Git repository, can have TypeScript check the project's `.js` files, and Conveyance reads only inside the project. So a comment with text and types stops the move there, unless the project's `jsconfig.json` or `tsconfig.json` has `"checkJs": false`. The same goes for settings that extend a file which Conveyance can't read, and the message now says so.

### Fixed

- Where TypeScript checks the file with `noUnusedLocals`, a comment stops the move when one of its links is all that uses an import or a function in the `.js` file. After such a move, TypeScript used to report that import or function as unused.

## [0.2.4] - 2026-12-27

### Added

- `conveyance move jsdoc` and `conveyance check jsdoc` read a project that has TypeScript 7.1 or a later 7, and give it the same moves and messages as with TypeScript 6. TypeScript 7 needs Node.js 20.16 or later. TypeScript 7.0 has another API, so a project that has it needs a newer one.

### Changed

- In a project that doesn't have TypeScript check its `.js` files, a comment with text and types, such as `@param {number} sum The total.`, moves like any other. It used to stop the move. Where TypeScript checks the file, because of `checkJs` in a `jsconfig.json` or `tsconfig.json`, `--checkJs` in a script of `package.json`, or `// @ts-check`, such a comment still stops the move, and the message says which of them it is.
- `@throws` with a type and `@public` no longer stop the move, since TypeScript's check doesn't use them.
- A JSDoc comment that has only types, such as `/** @extends {Setting<number>} */`, stays in the `.js` file, where TypeScript's check of the file uses it, and `conveyance` passes over it. It used to stop the move.

### Fixed

- Where TypeScript checks the file, a comment with a `@param` tag without a type stops the move also when the file uses the function as part of something else, as in `run(new Till())` or a class that implements an interface. TypeScript's check used to miss mistakes after such a move. A function in an object that the file only exports no longer counts as used.
- `conveyance move jsdoc` and `conveyance check jsdoc` find the comments in an object that a CommonJS file exports by name, as in `exports.shop = { ... }`, in an object that is a prototype, as in `Till.prototype = { ... }`, and on what a file adds, as in `shop.tills.count = ...` and `Object.defineProperty(shop, "rate", ...)`. Those comments used to stay in the `.js` file, and no message said so.
- `conveyance` lists the comment above `module.exports = class Till {}` once, not twice.
- A valid file on which TypeScript 6.0 overflows its stack no longer ends the run in a report of a fault. In such a file, a comment with a `@param` tag stops the move.
- The comment on a constant that an exported object only uses, such as `RATE` in `export const tax = { rate: RATE }`, stays on the constant. It used to be taken for the comment of `tax.rate`, so it moved there, or stopped the move of the whole project.
- A comment about the file, with `@fileOverview` or another such tag in capitals, stays in the `.js` file, and so does a `/**` comment with only a `biome-ignore` directive. Both used to move onto the declaration below.
- A comment goes above a `// @ts-ignore`, `// @ts-expect-error`, or `disable-next-line` line that is right above its declaration. It used to go between the two, out of the directive's reach.
- The comments on what an exported instance has, as with `export const till = new Till()`, move onto the declarations of `till.open` and the rest. They used to stay in the `.js` file, and no message said so.
- A comment no longer turns up on something that had none. When two exported things share a declaration, as two objects of one interface do, and only one of them has a comment on what they share, the move stops and names both.
- A comment on a function that is declared more than once gets one message. A second one used to say to keep one of two comments, which didn't help.
- A byte order mark at the start of a `.d.ts` file no longer stops the run with a message that the declaration on the first line is behind other code.
- A move keeps the byte order mark of a file whose first line is a comment that moves.

## [0.2.3] - 2026-12-26

### Added

- In a terminal, `conveyance init` asks what moves, and how, and writes it in the settings file. With the kind on the command line, and `--as` for `rdoc`, it asks nothing.
- `conveyance move jsdoc` moves the JSDoc comments of a JavaScript project onto the `.d.ts` files beside its `.js` files, as they are written, and `conveyance check jsdoc` checks them. `move { jsdoc }` in the settings does the same, and `conveyance init jsdoc` writes it. It reads the comments with TypeScript 4.9 to 6.0 from the project's `node_modules` folder, and needs Node.js. A comment with types in it stops the move, and one run moves either `rdoc` comments or `jsdoc` comments.
- `conveyance move --only <path>...` and `conveyance check --only <path>...` leave alone every comment outside those files and folders. A comment is inside when its file or its declaration's file is, and only the problems of those comments stop the run. A commit hook can give the names of the staged files.

## [0.2.2] - 2026-12-26

### Added

- `conveyance init rdoc --as=markdown`, or `--as=written`, writes the settings file of a project that has none, and never changes one that is there.
- The app for Windows 11 on x64 runs on a computer without Ruby.

## [0.2.1] - 2026-12-26

### Added

- A project can write what moves in `.config/conveyance/config.kdl`, such as `move { rdoc as=markdown }`. `conveyance move` and `conveyance check` then need nothing more on the command line. What the command line gives counts in place of the settings for that run. A mistake in the file stops every run.
- `conveyance.schema.kdl`, a KDL Schema, describes the settings file. The gem and the app contain it.
- The app for Linux on x64 with musl 1.2.5 or later, such as Alpine 3.20 or later, runs on a computer without Ruby.

### Fixed

- With `--as=markdown`, a hidden section with `--!>` in it stays hidden on RDoc's pages. The text after that mark used to show.
- A section that starts with `##--` is hidden too, as RDoc has it. With `--as=markdown`, its text used to be lost: it was in neither file after the move. With `--as=written`, no message said that RDoc's pages show it.
- With `--as=markdown`, a label stays when a list with letters, another labeled list, or a quotation is right below it. The label used to be lost.
- With `--as=markdown`, a TomDoc comment with an indented line of only `Examples` or `Signature` moves as it is, and no longer ends the run in a report of a fault.
- With `--as=markdown`, a line that is a comment to RD, such as `# # Ask the bank.`, goes into the signature file, where RDoc's pages don't show it. It used to be in neither file after the move.
- An `:include:` in a comment behind code on the same line, or with unusual white space in front of it, no longer makes Conveyance look for that file, which could be outside the project.
- `:startdoc:`, `:stopdoc:`, `:enddoc:`, `:doc:`, and `:nodoc:` stay in `lib/` when the comment they are in moves, and so does `:markup:` in a file's first comment. RDoc follows them for the code below too, so moving them changed which of that code it documents, or the markup it reads there.
- An `--as` without a form at the end of the command line is an error, also when an earlier `--as` has a form.

## [0.2.0] - 2026-12-26

### Added

- `--as=written` moves each comment as it is, for projects whose pages YARD builds.
- `conveyance move --dry-run`, or `-n`, writes nothing, lists what would move, and exits with 0.
- `conveyance help`, `conveyance help move`, and `conveyance help check` print the help, and `-h` after a command prints the help of that command.
- `--no-input` is there for scripts. No command asks a question.
- When a comment has text between `#--` and `#++`, which RDoc hides in a Ruby file, Conveyance says where RDoc's readers find that text once the comment is in a signature file.

### Changed

- **Breaking:** to move the comments, type `conveyance move rdoc --as=markdown` instead of `conveyance`. `conveyance` alone moves nothing, prints a short help, and exits with 2.
- **Breaking:** to check them, type `conveyance check rdoc --as=markdown` instead of `conveyance --check`, which exits with 2.
- **Breaking:** a comment moves whole. Its hidden sections and RDoc's directives, such as `:category:`, used to stay in `lib/`. Those that 0.1.0 left there stay, and `check` passes over them. In a project that passed before, `check` can find a comment that has nothing but an `:include:` line.
- With `--as=markdown`, no markup stops a move. A comment that Markdown can't say the same way takes the nearest form.
- In a folder that isn't a project's root, Conveyance no longer looks for a project above it.

## [0.1.0] - 2026-12-26

### Added

- The `conveyance` command moves each RDoc comment in a Ruby project's `lib/` onto the matching declaration in its `sig/`, as Markdown, and removes it from `lib/`. When it can't place every comment, it changes no file, and says which comments and why.
- `conveyance --check` writes nothing, lists what would move, and exits with 1 if anything would, for CI and pre-commit hooks.
- `-C` works on the project in another folder, `-q` prints only why the exit status isn't 0, and `--help` and `--version` print the help and the version.
- The app for Linux on x64 and for macOS on Apple silicon runs on a computer without Ruby.

[Unreleased]: https://github.com/setdef/Conveyance/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/setdef/Conveyance/releases/tag/v1.1.0
[1.0.0]: https://github.com/setdef/Conveyance/releases/tag/v1.0.0
[0.2.19]: https://github.com/setdef/Conveyance/releases/tag/v0.2.19
[0.2.18]: https://github.com/setdef/Conveyance/releases/tag/v0.2.18
[0.2.17]: https://github.com/setdef/Conveyance/releases/tag/v0.2.17
[0.2.16]: https://github.com/setdef/Conveyance/releases/tag/v0.2.16
[0.2.15]: https://github.com/setdef/Conveyance/releases/tag/v0.2.15
[0.2.14]: https://github.com/setdef/Conveyance/releases/tag/v0.2.14
[0.2.13]: https://github.com/setdef/Conveyance/releases/tag/v0.2.13
[0.2.12]: https://github.com/setdef/Conveyance/releases/tag/v0.2.12
[0.2.11]: https://github.com/setdef/Conveyance/releases/tag/v0.2.11
[0.2.10]: https://github.com/setdef/Conveyance/releases/tag/v0.2.10
[0.2.9]: https://github.com/setdef/Conveyance/releases/tag/v0.2.9
[0.2.8]: https://github.com/setdef/Conveyance/releases/tag/v0.2.8
[0.2.7]: https://github.com/setdef/Conveyance/releases/tag/v0.2.7
[0.2.6]: https://github.com/setdef/Conveyance/releases/tag/v0.2.6
[0.2.5]: https://github.com/setdef/Conveyance/releases/tag/v0.2.5
[0.2.4]: https://github.com/setdef/Conveyance/releases/tag/v0.2.4
[0.2.3]: https://github.com/setdef/Conveyance/releases/tag/v0.2.3
[0.2.2]: https://github.com/setdef/Conveyance/releases/tag/v0.2.2
[0.2.1]: https://github.com/setdef/Conveyance/releases/tag/v0.2.1
[0.2.0]: https://github.com/setdef/Conveyance/releases/tag/v0.2.0
[0.1.0]: https://github.com/setdef/Conveyance/releases/tag/v0.1.0
