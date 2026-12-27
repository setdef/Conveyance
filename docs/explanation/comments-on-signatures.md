# About doc comments on signatures

A method has two kinds of reader. One wants to call it. The other wants to change it. A doc comment is for both, since it says what callers may rely on, and so what a change has to keep true. A comment inside the method is for the second alone.

A signature is also for both. `def pay: (Integer amount) -> Integer` tells a caller what to give and what comes back, and tells somebody who changes the method what has to stay so. It says that in types, and a machine can check it. What types can't say is left to the comment: that the amount has to be positive, that the total grows by it, that nothing changes when the call raises.

So a signature and a doc comment are two halves of one contract. In a project with signature files, the halves are usually in two files. The question that Conveyance answers is what happens when they are in one.

## What it gives you

**The contract can be read in one place.** Open `sig/shop/till.rbs`, and all that a caller of `Shop::Till` may rely on is there, in a file with nothing else in it. This is an old idea. OCaml has it with `.mli` files, and C with its headers: the interface is a document, and the code behind it is a detail.

**The contract is reviewed as one.** When a pull request changes a signature file, it can affect callers. When it changes only the code, it shouldn't. With the comments among the code, a change of the contract looks like any other line.

**The comments that stay are about the code:** why a loop runs backwards, or which bug a line works around. A reader no longer has to work out which kind of comment a comment is.

**In JavaScript, C, and C++, people see your words.** For a package with `.d.ts` files, an editor reads those and not the `.js` files. For an installed library, there is nothing to read but its headers: what is behind them was compiled. A comment that stays in the code never reaches the person who points at the function.

## What it costs

**Two files are open where one was.** Somebody who changes `pay` doesn't see its contract above it. That is the strongest argument against the move, and it doesn't go away. The same is true of the types already, and people who keep signatures in separate files have chosen to live with that. If you find that the distance hurts, comments in the code may be right for you.

**Tools have to read signature files.** RDoc does so from 8.0, and YARD from 0.9.40. ([Some earlier versions of RDoc](../reference/compatibility.md#rdoc-before-80) do with the right `rbs` gem.) Doxygen always has, when `INPUT` in the `Doxyfile` lists them. The JSDoc tool reads only JavaScript. An editor plugin that takes its documentation from Ruby code alone has nothing to show after the move. [Try yours on a few files](../how-to/move-in-parts.md) before you move everything.

**Everything documented has to be declared.** A comment without a declaration has nowhere to go. In a project whose signatures are far behind its code, most of the work is to write them.

**In C and C++, a better sentence can take a build.** When you change a comment in a header, every file that includes it is compiled again. In a source file, it would be one. Doxygen's manual gives [two more reasons](https://www.doxygen.nl/manual/docblocks.html) to write comments there: the header stays compact, and whoever changes a function has its documentation at hand. They are good reasons for the person who writes the code. The header is for all the others.

## When to keep the comments in the code

- **When a tool writes the signature files from the code.** `tsc` can make `.d.ts` files from JavaScript or TypeScript, rbs-inline makes RBS from comments in Ruby, and [makeheaders](https://www.hwaci.com/sw/mkhdr/makeheaders.html) makes headers from C. The contract is written in the code then, types and all, and the generated file is a copy.
- **When the types are in the code already.** A TypeScript project has the signature and the comment side by side in its `.ts` files. There is nothing to bring together. The same goes for a C++ library that is only headers.
- **When nobody outside includes your headers,** and the project takes long to build. In an application, the people who read a header have the source file too.
- **When there are no signatures,** and nobody plans to write any.

## Why a tool, and why it runs again

Anyone could move the comments by hand, once. Two things speak for a tool. A comment that lands on the wrong declaration, or loses its last line on the way, looks fine to a tired reader, and a program can [compare what the documentation said before and after](whole-moves.md#how-it-checks-that-nothing-was-lost). And the move doesn't stay made: people are used to writing a doc comment above the code. So [the check](../how-to/check-in-ci.md) matters as much as the move, and running the move again has to be harmless.
