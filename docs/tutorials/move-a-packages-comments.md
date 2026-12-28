# Move a package's comments

In this tutorial, we take a JavaScript class of four methods whose comments are in its code and whose types are in a declaration file, and bring the two together. Along the way, we read a message from Conveyance and act on it, look at what a move changes, and see how a check catches the next comment that lands in the code.

It takes about 15 minutes. You need [Node.js](https://nodejs.org/) 20.16 or later with npm, [Git](https://git-scm.com/), an editor, and a terminal. If you know what a class and a method are, you know enough JavaScript. You don't have to know TypeScript.

## Make a package to practice on

We are going to work on a till, the drawer that a shop keeps its money in. Make a folder for it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir till
cd till
git init --quiet
```
<!-- SPDX-SnippetEnd -->

Every JavaScript package has a manifest. Save this as `package.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "name": "till",
  "version": "1.0.0",
  "type": "module",
  "exports": {
    "types": "./till.d.ts",
    "default": "./till.js"
  }
}
```
<!-- SPDX-SnippetEnd -->

Next, the code. Save this as `till.js`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```js
/**
 * A till that takes payments in cents.
 *
 * @example
 * const till = new Till(500)
 * till.pay(250) // 750
 */
export class Till {
  #total

  /** Opens a till with `float` cents in it. */
  constructor(float) {
    this.#total = float
  }

  /** The money in the till, in cents. */
  get total() {
    return this.#total
  }

  /**
   * Adds `amount` cents, and returns the new total.
   *
   * @throws {RangeError} When `amount` isn't positive.
   */
  pay(amount) {
    check(amount)
    return (this.#total += amount)
  }

  /** Takes all the money out, and returns how much it was. */
  empty() {
    const total = this.#total
    this.#total = 0
    return total
  }
}

/** Stops a payment that would take money out. */
function check(amount) {
  if (amount <= 0) throw new RangeError('amount must be positive')
}
```
<!-- SPDX-SnippetEnd -->

Last, the types. An editor reads them from a declaration file beside the code. Save this as `till.d.ts`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ts
export class Till {
  constructor(float: number)
  get total(): number
  pay(amount: number): number
}
```
<!-- SPDX-SnippetEnd -->

Now look at `pay` in each file. What may you give it, and what does it do then? The declaration says that `amount` is a number, and not that it has to be positive. The comment says that it has to be positive, and not what happens to a string. Together they are the whole contract, and somebody who opens either file sees half of it.

An editor has the same trouble. For somebody who uses this package, it reads `till.d.ts` alone, so it shows the types of `pay` and none of the words.

## Install Conveyance

Conveyance asks TypeScript what each comment is about, so the package needs both:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm install --save-dev @setdef/conveyance typescript@7
```
<!-- SPDX-SnippetEnd -->

Let's check that the command is there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance --version
```
<!-- SPDX-SnippetEnd -->

It prints two lines: the version of Conveyance, and the Ruby inside it. You don't need a Ruby.

Tell Git to pass over the installed packages, and commit the rest, so that we can see later what changed. Save this as `.gitignore`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
node_modules/
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit --quiet --message "Add a till"
```
<!-- SPDX-SnippetEnd -->

## Say what moves

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance init jsdoc
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: wrote .config/conveyance/config.kdl:
move { jsdoc }
```
<!-- SPDX-SnippetEnd -->

JSDoc is the name for comments like ours, which start with `/**`. Conveyance has written down in a [settings file](../reference/settings.md) that they move in this project, so we don't have to say it again.

## See what would move

`conveyance check` looks at the project and never changes a file, so you can run it as often as you like:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance check
```
<!-- SPDX-SnippetEnd -->

While it works, it says what it is doing, such as `conveyance: reading the project`. We leave those lines out on this page. Then it prints:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
till.js:31: Till#empty has no declaration. Declare it in till.d.ts.
conveyance: changed no file: 1 of 5 doc comments can't move, and this version moves the others only once it can
```
<!-- SPDX-SnippetEnd -->

This isn't a mistake of yours. We left something out on purpose, and Conveyance found it. Read the first line from left to right: where the comment is, what it is about, what is wrong, and what to do. There are five doc comments, and four have a declaration to go to. The fifth is on `empty`, which we never declared.

Notice that Conveyance doesn't offer to move the other four. In this version, they wait until the fifth can move too. ([Why?](../explanation/whole-moves.md#why-one-comment-holds-up-the-others))

So let's declare `empty`. Change `till.d.ts` to this, with one method more at the end:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ts
export class Till {
  constructor(float: number)
  get total(): number
  pay(amount: number): number
  empty(): number
}
```
<!-- SPDX-SnippetEnd -->

And check again:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance check
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
till.js:1: Till -> till.d.ts:1
till.js:11: Till#constructor -> till.d.ts:2
till.js:16: Till#total -> till.d.ts:3
till.js:21: Till#pay -> till.d.ts:4
till.js:31: Till#empty -> till.d.ts:5
conveyance: 5 doc comments would move
```
<!-- SPDX-SnippetEnd -->

Now each comment has a line, with an arrow from where it is to where it would go.

## Move the comments

Before you run the next command, count the comments in `till.js` that start with `/**`. There are six, and five would move. Which one stays, and why?

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
till.js:1: Till -> till.d.ts:1
till.js:11: Till#constructor -> till.d.ts:2
till.js:16: Till#total -> till.d.ts:3
till.js:21: Till#pay -> till.d.ts:4
till.js:31: Till#empty -> till.d.ts:5
conveyance: moved 5 doc comments
```
<!-- SPDX-SnippetEnd -->

Open `till.js`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```js
export class Till {
  #total

  constructor(float) {
    this.#total = float
  }

  get total() {
    return this.#total
  }

  pay(amount) {
    check(amount)
    return (this.#total += amount)
  }

  empty() {
    const total = this.#total
    this.#total = 0
    return total
  }
}

/** Stops a payment that would take money out. */
function check(amount) {
  if (amount <= 0) throw new RangeError('amount must be positive')
}
```
<!-- SPDX-SnippetEnd -->

The comment on `check` is left. The file doesn't export that function, so nobody outside can call it. What it does isn't part of the contract, and its comment stays with the code.

Now open `till.d.ts`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ts
/**
 * A till that takes payments in cents.
 *
 * @example
 * const till = new Till(500)
 * till.pay(250) // 750
 */
export class Till {
  /** Opens a till with `float` cents in it. */
  constructor(float: number)
  /** The money in the till, in cents. */
  get total(): number
  /**
   * Adds `amount` cents, and returns the new total.
   *
   * @throws {RangeError} When `amount` isn't positive.
   */
  pay(amount: number): number
  /** Takes all the money out, and returns how much it was. */
  empty(): number
}
```
<!-- SPDX-SnippetEnd -->

This file is the contract now: what you give, what you get, and what happens. It is also the file that editors read, so somebody who uses the package sees your words when they point at `pay`.

Run the move once more, to see what happens when there is nothing to do:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance: every doc comment is on its declaration
```
<!-- SPDX-SnippetEnd -->

Running it again is always safe.

Commit the move:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit --quiet --message "Move the doc comments onto the declarations"
```
<!-- SPDX-SnippetEnd -->

## Catch the next one

Habits are strong. Sooner or later, somebody writes a comment above a method in a `.js` file again. Let's be that somebody, and add a method to `till.js`, right below `empty`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```js
export class Till {
  #total

  constructor(float) {
    this.#total = float
  }

  get total() {
    return this.#total
  }

  pay(amount) {
    check(amount)
    return (this.#total += amount)
  }

  empty() {
    const total = this.#total
    this.#total = 0
    return total
  }

  /** Whether there is no money in the till. */
  isEmpty() {
    return this.#total === 0
  }
}

/** Stops a payment that would take money out. */
function check(amount) {
  if (amount <= 0) throw new RangeError('amount must be positive')
}
```
<!-- SPDX-SnippetEnd -->

Declare it in `till.d.ts`, on the line after `empty(): number`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ts
  isEmpty(): boolean
```
<!-- SPDX-SnippetEnd -->

And run the check:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance check
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
till.js:23: Till#isEmpty -> till.d.ts:21
conveyance: 1 doc comment would move
```
<!-- SPDX-SnippetEnd -->

`conveyance check` also ends with an exit status of 1, which programs take for a failure. That is all that a CI job or a Git hook needs to stop a commit like this one.

You know what to do about it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance move
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
till.js:23: Till#isEmpty -> till.d.ts:21
conveyance: moved 1 doc comment
```
<!-- SPDX-SnippetEnd -->

## What you have done

You have a package whose contract is in one file, and a check that keeps it there. You read a message, found what was missing, and fixed it, which is most of the work in a bigger project too.

To do the same in a project of your own, go on with [How to move a JavaScript project's comments](../how-to/move-javascript-comments.md). If a step here didn't work, or you got stuck, ask on [the forum](https://forum.setdef.com/c/conveyance).
