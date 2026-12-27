# About types in JSDoc comments

A JSDoc comment can do two jobs. It tells people what a function is for, and it can tell TypeScript which types the function takes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```js
/**
 * Adds `amount` cents, and returns the new total.
 *
 * @param {number} amount
 */
```
<!-- SPDX-SnippetEnd -->

In a project with `.d.ts` files, the second job is usually done elsewhere: the declaration has the types, and `{number}` in the comment is a courtesy to the reader. The comment can move, types and all.

In some projects, it is more than that. They have TypeScript check the JavaScript itself, with `checkJs` or `// @ts-check`. There, the comment is code.

## Why the declaration file doesn't help

It would seem that the types are safe, since `till.d.ts` has had them from the start. But TypeScript never uses a declaration file to check the JavaScript file beside it. `till.d.ts` describes `till.js` to everybody else. When TypeScript reads `till.js` itself, it has only what is in that file.

Take `{number}` out, and `amount` can be anything. TypeScript doesn't compare it with anything any more, so a mistake that it used to report goes through, and the build stays green. Nobody would connect that with a commit that moved some comments.

## Why Conveyance stops there

Conveyance could leave such comments where they are without a word. Then `conveyance check` would pass while the words of those comments never reach the people who use the package. It could also move the text, leave the types, and split each comment by itself. That would write a second comment that nobody asked for.

So it stops, and leaves the choice to you. There are [two good answers](../how-to/move-javascript-comments.md#4-decide-about-types-in-comments). Move the text by hand and leave a comment with types alone, which Conveyance passes over from then on. Or take the types out, where the check can do without them.

A comment that never had any text, such as `/** @type {Map<string, Till>} */`, has nothing for a reader. Conveyance leaves it and doesn't mention it.

## Why it can seem too careful

Whether TypeScript checks a file depends on settings that can be in many places: in any `tsconfig` file, in one that extends another, at the top of a repository with many packages, or in a script. Conveyance looks at [those that are in the project](../reference/javascript.md#types-and-tags-that-typescript-checks). It doesn't read settings outside the project, so when a file there might turn the check on, it assumes that it does. To stop at a comment that could have moved costs you a minute. To weaken a check without telling you could cost much more.

If you know better, you can say so: `"checkJs": false` in the project's `tsconfig.json` settles it.

The caution also goes for tags without a type. In versions before TypeScript 7, a plain `@param amount` in a checked file makes that parameter required, and without the tag it is optional. When the file calls the function, taking the tag away can hide a call with too few arguments. So Conveyance stops at those too, and only there.
