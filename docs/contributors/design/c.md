# C and C++

How Doxygen comments move from a project's C and C++ source files onto the declarations in its headers. [How Conveyance takes a language](languages.md) covers what isn't about C or C++. The behavior of Doxygen described here was seen by running Doxygen 1.9.1, 1.9.4, 1.9.8, 1.12.0, 1.13.2, 1.14.0, and 1.18.0.

## Who answers what

**Doxygen says what a comment documents, and which declaration goes with a definition.** Its rules for both are many: it joins methods that are defined outside of their class, overloads, templates, operators, and namespaces, and reads four styles of comments. Conveyance runs the Doxygen that a person has on their `PATH`, and reads its XML.

**Doxygen never says where a comment is.** Its XML has the place of a function and of its declaration, and the text of the comment. So Conveyance puts a *mark*, a word that nobody writes, in the place of each doc comment. What has the mark in the XML is what the comment documents.

**Conveyance finds the comments and the statements itself.** `Lexer` takes a file apart into comments, directives, and code, as a compiler does before it knows what anything means. `CodeReader` puts the code together into statements, each up to a `;` or a brace. Conveyance needs those for one thing that Doxygen doesn't say: where a declaration starts, which can be lines above its name.

**Which header belongs to a source file comes from their paths,** and not from Doxygen. `Homes` goes by the name of the file, and then by how many folders the two paths share. How deep the folders are in one another doesn't count, since `include/shop/till.h` belongs to `src/till.c`.

## The five parts

Five objects each have the answer to one question. The rest of the code asks them, and what is behind each is its concern alone.

| Question | Object | What is behind it |
| - | - | - |
| What does a file have? | `CodeFile` | `CodeReader` goes over the text once. `Code` gets every part of it, and from that come the statements and the `Copy` for Doxygen. `Branches` knows which `#if` the code is in, and `Nesting` how deep in braces. |
| What does a comment say? | `DocComment` | `Comments` finds them, `Waiting` has those that code follows, `Words` has the text without its marks, and `Vocabulary` the project's commands. |
| What does Doxygen document? | `Records` | `Things` has the documentation under each name. Doxygen has a member once for each file, class, or namespace that it lists it in. `Joining` puts these together into one `JoinedMembers`. It goes by the types of the parameters, where `Template` has the number of each template parameter in place of its name, since Doxygen takes a method template with other names for another one. |
| Who can use it? | `Linkage` | `Constancy` has the rule for constants, which differs between C and C++. |
| Where does a comment go? | `Destinations` | A comment on a member, on a namespace, and on nothing that Doxygen has are a class each. Each kind of thing that Doxygen documents answers with one method, and gets a `SourceComment`, which has the code below the comment and a `HeaderView`, what the headers offer its file. The answer is a `Destination`, `Nowhere` with a reason, or nil when the comment stays. |

**The statements and the copy come from one walk,** so they can't disagree about what is in a branch, or in which block a line is. A statement in the body of a function or in a table is left out, because nothing outside of the file can use what is there. `Block` decides that from the code in front of the brace, before Doxygen has read anything. `Linkage` decides it for everything else, from what Doxygen says.

## The copy that Doxygen reads

**Doxygen never sees a project's files.** It gets a copy of each, with as many lines, in which:

- **every doc comment is a mark,** with the command in front that says what the comment is about, if it has one, and every other comment is gone
- **every branch of an `#if` is there,** one below the other, without the directives
- **every string is blank,** and every `\`, `@`, and `#` is gone
- **every macro has another name than in the project,** and stands for nothing
- **every type of callback in a header is a variable,** since Doxygen 1.18.0 takes a function with a callback of one type for one with a callback of another, unless it doesn't know that they are types
- **the file has a number for a name**

A copy does three jobs at once:

- **It is safe.** A command such as `\include`, in a comment or through an alias, has Doxygen read any file on the computer, and so does an `#include`. What starts one isn't in the copy, so there is no list of dangerous commands to keep up with Doxygen.
- **It is complete.** With the project's directives, Doxygen passes over every branch that is off. In lwIP, that was 1,377 of 1,713 comments.
- **Its lines are right.** Up to version 1.14.0, Doxygen counts too few lines below a comment that starts on the line of a `#define`.

**The braces of several branches are one set of braces in the copy.** Where two branches each open the body of a function that is closed below them, `Balance` ends the head of the first with a `;`. Where a branch is another way to write part of a statement, such as one of two return types, only the first is there, and `Choice` has that rule. A comment in another one is a problem, since nothing says what it is on, unless it is on a parameter. A branch under `#if 0` isn't on any computer, so `Choice` leaves it out too. When a brace stays open to the end of a file all the same, the run stops at the file: Doxygen would take what is below for the body of a function, and the comments there would stay without a message.

**A call without a semicolon ends where the code below it starts a declaration.** A macro such as `module_init(till_start)` works without a semicolon, and Doxygen takes its call for the head of a function. In a `.c` file, it then takes everything up to the next `{` for the types of parameters, as C had them before 1989, and every comment on the way for one on the macro. `OpenCall` tells the two apart by the code: a type, a constructor, or a unit test on a later line is another declaration, unless it declares a name from the parentheses of the call. An attribute of a compiler's, as in `__attribute__((cold))`, and a call behind `static` are parts of what is below, so neither ends. The copy then has `;{};` behind the call, since only a brace ends such a head, and Doxygen loses a comment right behind a brace that closes nothing. A comment such as `///<` behind the call stays in front of that, or it would be on the next thing. A word in capitals below the call could be a macro behind the type, as in `LIB(int)` above `WINAPI pay(void)`, so nothing is certain there, and a comment between the two gets a message.

- **The comment itself doesn't decide,** though it shows where a declaration starts. It is gone after the move, so the call would go on again, and the documentation before and after would have other entries.
- **The macros' names don't decide either.** Every project has others, and Doxygen leaves out only those in capitals that fit on one line.

**A mark has two halves,** a brief description and the rest. In some moves, Doxygen loses one of them alone, as it does when a free operator is also a `friend`.

**What a comment says decides whether it gets a mark.** One with `\file`, `\defgroup`, or another command that says what the comment is about isn't about the code below it, so it gets none, stays, and is no problem. `\fn` and four others [get two](#a-comment-that-says-what-it-is-about). The same goes for a comment in the body of a function, on a value of an array, or in a type of a source file: Doxygen 1.18.0 would give one on a value to the array itself. `Vocabulary` has the commands, and looks into the aliases of the project's `Doxyfile`. `\cond` and `\endcond` stay in the copy as they are, since Doxygen has to leave out what is between them.

**Where a comment stands decides it too.** One above an `#include` is about the file, also without `\file`. Doxygen puts it on the first function or namespace below, where it would be the rival of the comment that is on that. It gets no mark in a header either, for the same reason. So `Waiting` holds each comment back, and gives it its mark only when `CodeReader` comes to code, or to the end of the file. Other comments and directives in between don't count, so an include guard or an `#if` around the first `#include` changes nothing. A comment behind code, such as `///<`, is on what is in front of it.

**Some code can't have a name, and a comment above it gets no mark.** Doxygen holds on to a comment on an assertion, on `extern "C" {`, or on an empty declaration, and puts it on the next function. `NextCode` has what the grammar of the language lets stand without a name, which is a short list that no project adds to. A macro in between, as in `#define FOUR 4` above an assertion about it, takes the comment first. The other ways that were weighed:

- **Compare the line of what Doxygen documents with the line of the code below the comment.** It needs no list. But Doxygen has the line of a name, which in `typedef struct { … } till_t;` is the last one, and a namespace has the line of whichever file came first. In a header, the declaration would still have the comment, as a rival of the one that moves there.
- **Take a macro's call for one of these when its name says so,** such as `BUILD_ASSERT`. Doxygen documents the macro itself with that comment, so it never goes on to the function below, and its message has what to do.

**Doxygen says when a comment is on a parameter.** The mark is then in the `<param>` of the function, also for the types that C had behind the parentheses before 1989, as in `int pay(amount) int amount; { … }`. So the reader doesn't have to know such a function when it meets a comment in it.

**Doxygen can show one comment on several things, and it is on one of them.** `Destinations` asks each where the comment goes. What only its file can use has no answer, so the first answer counts, and the comment stays when there is none. Where the others would have a wrong answer, they are left out before:

- **A method that overrides another** and has no comment gets that of the base class from Doxygen, unless `INHERIT_DOCS` is off, as Conveyance has it. To pass over each method with `<reimplements>` in the XML would be wrong, since an override with a comment has that too.
- **What a `using` takes over,** as in `using Till::pay;`, is on the page of the class or namespace with the `using` too. `Usings` leaves it out, by the code. In the XML, `<definition>` has `Till::pay` in both places, but it also has that for a method of `shop::Till` that is defined below `using namespace shop;`.
- **A special version of a template,** such as `Drawer<int>`, has on its page the methods that only the template defines. Doxygen 1.13.2 and later do this, and 1.12.0 doesn't. A special version in a header has the same answer as the template, and one in a source file has none.
- **A function** has the comments on its parameters too, so `Parameters` answers first.

The other way that was weighed is to take what is defined in the comment's file. One file often defines both. No move changes a base, a `using`, or a template, so what the pages show in the other places follows from the comment itself, before the move and after it.

**The documentation that the core compares is the set of comments under each name,** as Doxygen placed their marks, and not the text of the pages. So a difference in what Doxygen makes of a comment's text alone, as when `\ref till` stands in another file, isn't found.

## A comment that says what it is about

**A comment with `\fn` moves when it is about the very thing below it,** and Doxygen alone knows whether it is. It goes by overloads, namespaces, templates, and qualifiers, and it takes `\fn pay` only for a function without parameters or for the one method of that name in its class. So such a comment gets two marks: one with the command, and one without it, right above the code. What has both is what the comment is about, and right there. When nothing has both, the comment stays without a problem, since where it stands says nothing.

- **`MarkPair` has the rule,** and `Definition` leaves out a mark without its partner, so no other code knows of commands. The comment is then gone from the documentation that the core compares, also when the move is why Doxygen no longer takes the command. Inside a class template, Doxygen doesn't take `\fn T Drawer<T>::take(T)` for the method, though it does outside, so that move stops.
- **The marks without a command are all right above the code,** below the last of several comments. Doxygen adds a comment to one with a command that follows it, so a mark in between would be on what the next command is for.
- **What is behind the command goes through `Lexer`,** like the project's code, and for the same reason: nothing in it can start another command.
- **Five commands count:** `\fn`, `\var`, `\property`, `\namespace`, and `\overload`. The others are for things such as a type or a macro. No other file can use one that a source file defines, so the comment above it would stay with a mark too.
- **Two commands in one comment are two comments to Doxygen,** so such a comment doesn't get a mark.

The other ways that were weighed:

- **Compare the command with the code below, as text.** Conveyance would need Doxygen's rules for what a command matches, and would be wrong wherever the two differ.
- **Compare the line of what has the mark with the line of the code.** Doxygen has the line of a name, a namespace has that of whichever file came first, and a method that a class declares has that of the declaration.
- **Run Doxygen twice,** with the commands and without. It gives the same answer, and Doxygen takes most of the time of a run.
- **Leave the command out of the copy.** A comment on another function would move onto the one below it.

## What Conveyance takes from a `Doxyfile`

Conveyance reads the `Doxyfile` nearest to the root, and passes on only what says how to read code and comments. `Dialect` has the list. Doxygen never gets the file: with `INPUT_FILTER` and others, it would run the programs that are named there.

**`PREDEFINED` matters most,** since a project can declare its functions through a macro, as in `API_EXPORT(int) pay()`. Only the project's authors know what such a macro stands for, so the message about one asks for it there. `Dialect` adds what every compiler knows, such as `__attribute__`.

**Conveyance has Doxygen expand no other macro.** A project's headers can define one name in two ways, and with both branches there, neither is right.

## Which files are left out

A project says in its `Doxyfile` which files aren't its own to document, with `EXCLUDE` and `EXCLUDE_PATTERNS`. `LeftOut` answers for each file whether it is one of them. Doxygen could answer that itself only by running in the project with the project's `Doxyfile`, which it never gets. So Conveyance goes by the names of the files.

**`INPUT`, `RECURSIVE`, and `FILE_PATTERNS` leave nothing out.** What they don't reach isn't in the pages, but that has many reasons. A project can build its pages from the headers and some examples, and still want the comments from its other source files in the headers. If those files were left out, nothing in them would move, and the check would pass.

**Doxygen's `EXCLUDE` is narrower than it looks.** It turns the setting into a list of files, and takes from a folder only what `FILE_PATTERNS` and `RECURSIVE` would have it read there. It also asks the patterns only about what it finds in a folder, and not about what `INPUT` lists. So it can read a file in an excluded folder when `INPUT` lists that file. Conveyance leaves it out all the same. To do otherwise, it would have to follow Doxygen's whole search, for a `Doxyfile` that excludes a source file and lists it too.

**A pattern has to fit a name, or the whole path from the root of the disk.** That is why `vendor/*` fits nothing, in every version. Doxygen asks about each folder on the way too, so `vendor` leaves out a folder with that name.

**Doxygen's answer can depend on what the `Doxyfile` doesn't say. A file is then left out only when it is left out in every case.** A check in CI would otherwise fail for what nobody can move at their desk.

- **Capitals:** Doxygen doesn't go by them on macOS and Windows, and does on Linux. So they count. `CASE_SENSE_NAMES = NO` is the same on each system. `YES` isn't: up to 1.13.2, it changes nothing on macOS and Windows.
- **Links:** Doxygen 1.9.4 doesn't notice links, so it ignores `EXCLUDE_SYMLINKS`. It and 1.9.1 give what is behind a link to a folder the name of the link, where 1.9.8 and later take the name of the folder. So `EXCLUDE` leaves out nothing through a link, and `EXCLUDE_SYMLINKS` doesn't count.
- **The folder that Doxygen runs in,** where the paths start, isn't in the `Doxyfile`. It is the one of the `Doxyfile` or the project's root, by which has more of the paths in `INPUT` and `EXCLUDE`. When both have as many, both have to leave a file out.
- **Where the project is:** `*/test/*` fits every file of a clone in `~/test/shop`. Doxygen then has no pages at all. Such a pattern counts from the project's root on.

**What isn't known leaves nothing out.** `RunSettings` drops each value with something that a build or a shell fills in. `Doxyfile#paths` drops all of a setting's values when a line below could bring others from elsewhere, as an `@INCLUDE` does.

**The names are read before the files.** `NameTree` passes over what it can't list, because a folder that is left out must not stop a run, and which ones are left out isn't known yet.

The other ways that were weighed:

- **Have Doxygen list the files,** from copies of the settings about files alone. It would answer for this system, this version, and one folder to run in. It would also read the project's files as they are, where a command such as `\include` has it read any other file.
- **Read every file, and drop the comments of those that are left out.** Copied code that can't be taken apart would stop the run.

## What stays, and what stops

**`Linkage` decides whether other files can use something,** by the rules of the language: `static`, an unnamed namespace, a type in a source file, and `main` keep it in its file, and so does a constant in C++ that no header declares. A comment on such a thing stays without a message. For anything else, a missing declaration is a problem.

**A function that a header mentions and Doxygen doesn't join gets a message of its own.** "Declare it" alone would ask for a second declaration when the header has the right one. `Lookalike` compares the two as Doxygen reads them, so a macro that `PREDEFINED` already covers is in neither. A macro that is left in one of the two alone is the reason, and the message has what to write for it. The files can both have that macro, since Doxygen leaves out the call of one that has a line to itself, so the message doesn't say where it is. Nothing in the code says whether the header has the same function with types that are written in another way or another function with the same name, so the other message has both.

**A unit test has no declaration either,** so a comment on one stays. For the macros of the test frameworks, Doxygen has many answers: a function called `TEST`, nothing at all, or the macro on the line above. So `UnitTest` goes by the code below the comment. It takes the words in a macro's name, and not a list, because a framework has dozens of such macros, and projects make some for themselves. The tests of Unity are functions, and only a file that includes `unity.h` can have one. One that a header declares moves all the same, as a runner that people write by hand needs that.

**A namespace has no one declaration.** Its comment moves when the header that belongs to the file opens the namespace, or when one header alone does.

## What runs

- **One program runs, the Doxygen on the `PATH`,** which Conveyance looks for itself in the absolute folders there, as it does for Node.js.
- **The copies are in a folder in the project,** since Conveyance writes only there. Its name starts with `.conveyance`, so the patterns of most tools pass over it, and Conveyance does too. The `.gitignore` in it has Git pass over it. Conveyance removes the folder after each reading, but can't when somebody kills the run.
- **Doxygen gets up to three tries.** Version 1.18.0 on Apple silicon ended with a fault in 2 of 40 runs, on the same files that it read the next time.
- **It runs with one thread,** which is its default. With more, its output differs from run to run.
- **A `Reader` keeps what it read,** since a move asks about the same files more than once, and Doxygen and its XML take most of the time.

## The other ways that were weighed

- **libclang.** It reads the one branch of an `#if` that is on, and needs the headers that a build has, so a person would have to build a project before they can move its comments. It put a comment with `\fn` on the wrong function, and found none behind a member or on a `#define`. It can't make the documentation to compare, and would add 64 MB to the app.
- **Tree-sitter.** It knows only the comment right above something, and took a class with an export macro for something else.
- **Doxygen's code in the app.** The app would have to be under the GPL.
- **The project's own files and `Doxyfile`, as they are.** Doxygen would run what the `Doxyfile` names, and pass over the branches that are off.
- **A list of commands to take out of the comments,** in place of marks. A command of a later Doxygen would get through, and the comparison would depend on what each version makes of a text.
- **Copies in the system's temporary folder.** Conveyance would write outside of the project, and other accounts could get at the copies.

## Traps

- **Doxygen gives a definition the types of its declaration once that has a comment.** A signature holds for one reading, so `Joining` numbers all things by their order in the code, which no move changes.
- **Doxygen has a member once for each file or class that it lists it in,** and its marks can be at any of them. `Joining` puts together those with one body.
- **`friend` declares nothing that a comment can go onto,** though Doxygen lists it like a declaration.
- **The first word of a statement can be a macro on a line of its own,** such as `SHOP_BEGIN_DECLS`. `Opening` takes it for a part of the file by its name, and `MacroLine` otherwise decides whether it is a part of the declaration below it.
- **A header can declare a name in two branches.** The comment goes onto the first. The project's pages then have it only when Doxygen reads that branch.
- **Doxygen looks at the end of a file's name** to tell C from C++, so a copy keeps it.

## What it doesn't do

- It doesn't read templates that are defined in files such as `.tpp`, `.inl`, or `.ipp`, and no message says so.
- It doesn't move a comment on a parameter, and stops there.
- It doesn't follow `@INCLUDE` in a `Doxyfile`, or go by a value with a variable such as `$(HOME)` or `@VERSION@` in it.
