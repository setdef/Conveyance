# How to move a JavaScript project's comments

This guide shows you how to move the JSDoc comments of a JavaScript project from its code onto its declaration files, so that the people who use it see them in their editors.

You need:

- [Conveyance](install-conveyance.md), and Node.js
- TypeScript in the project or in a folder above it, from 4.9 to 6.0, or 7.1 or a later 7 ([all versions](../reference/compatibility.md#javascript-projects))
- [a declaration file beside each JavaScript file](../reference/javascript.md#files) whose comments are to move: `till.d.ts` for `till.js`
- a clean Git working tree, so that you can look at what changed and take it back

If TypeScript writes your declaration files from the JavaScript, stop here. `tsc` copies the comments into them, and writes the files again at each build, so the comments belong in the code. Conveyance is for declaration files that people write. ([When to keep the comments in the code](../explanation/comments-on-signatures.md#when-to-keep-the-comments-in-the-code))

## 1. Install TypeScript if the project doesn't have it

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm install --save-dev typescript@7
```
<!-- SPDX-SnippetEnd -->

Conveyance asks it which comment is about what. Your project doesn't need a `tsconfig.json`.

If Yarn installs your packages with Plug'n'Play and TypeScript is version 7, also run `yarn unplug --all typescript`, since a program can't start from inside a zip file.

## 2. Write down what moves

In the folder that has the project's `package.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance init jsdoc
```
<!-- SPDX-SnippetEnd -->

It writes `.config/conveyance/config.kdl`. Commit that file.

## 3. See what would move

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance check
```
<!-- SPDX-SnippetEnd -->

If every line has an arrow, go on. If lines say what is wrong instead, each says what to do about it, and nothing moves until all of them are gone. [How to fix what stops a move](fix-what-stops-a-move.md) has more about each.

If you expected more lines, look for JavaScript files without a declaration file beside them. Conveyance passes over those without a word.

## 4. Decide about types in comments

If your project has TypeScript check its JavaScript, with `checkJs` or `// @ts-check`, comments with text and types stop the move. TypeScript [needs the types where they are](../explanation/types-in-jsdoc-comments.md). For each, choose one:

- **Split the comment.** Move the text to the declaration file by hand, and leave the types:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```js
  /**
   * @param {number} amount
   * @returns {number}
   */
  export function pay(amount) {
    return amount
  }
  ```
  <!-- SPDX-SnippetEnd -->

  Conveyance passes over a comment that has only types.
- **Take the types out of the comment,** when the check can do without them.

If TypeScript doesn't check your JavaScript, types in comments move with the rest, and you can skip this step. The reference lists [which tags stop a move](../reference/javascript.md#types-and-tags-that-typescript-checks).

## 5. Move the comments

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance move
git diff
```
<!-- SPDX-SnippetEnd -->

Run the project's tests, linters, and type check. If you want it all back, run `git restore .`.

## 6. Check what people get

- **The package has to include the declaration files.** Look for them in the list that `npm pack --dry-run` prints. If `files` in `package.json` leaves them out, add them.
- **`package.json` has to lead to them.** TypeScript finds a `.d.ts` file beside the file that `exports` or `main` leads to. When they are elsewhere, `types` has to lead there.
- **Pages that the JSDoc tool builds from `.js` files lose the comments that moved.** Build them from the declaration files instead, with a tool that reads those, such as [TypeDoc](https://typedoc.org/) with the `.d.ts` files as its entry points.

## 7. Commit, and keep the comments there

Commit the move by itself, so that it is easy to review. Then have [your CI](check-in-ci.md) or [a Git hook](check-before-a-commit.md) run `conveyance check`, or the next comment will be in the code again.
