# JSDoc comments

`jsdoc` comments move from a project's JavaScript files onto the declarations in the declaration files beside them. The project's TypeScript says what a comment documents, and what is declared.

## Files

Conveyance reads a JavaScript file and its declaration file together, when both are in the same folder and have the same name:

| JavaScript file | Declaration file |
| - | - |
| `till.js` or `till.jsx` | `till.d.ts` |
| `till.mjs` | `till.d.mts` |
| `till.cjs` | `till.d.cts` |

It looks everywhere below the project's root, except in:

- folders of installed packages: `node_modules`, `vcpkg_installed`, and `vendor/bundle`
- a folder of vcpkg's, which has `.vcpkg-root` in it
- an unpacked app of Conveyance's
- files and folders whose names start with a dot
- a folder with a `package.json`, which is a project by itself

> [!WARNING]
> A JavaScript file without a declaration file beside it is passed over, and no message says so. Its comments stay, and `conveyance check` passes.

## Comments that move

A `/** */` comment moves when TypeScript takes it for the documentation of something that the module exports:

| In the JavaScript file | The name in messages |
| - | - |
| A function, class, or constant | `pay` |
| What an instance has: a method, field, getter, or `constructor` | `Till#pay` |
| A setter | `set Till#total` |
| What a class or an object has | `Till.open` or `tills.first` |
| The default export, and what it has | `default` and `default#pay` |
| What `module.exports` is, and what it has | `module.exports` and `module.exports#pay` |

What an exported value has is found also when the file makes the value away from its name, as in `export const till = makeTill()`.

A comment always moves as it is written, and takes the indentation of its declaration. It goes above a `// @ts-expect-error`, `// @ts-ignore`, or `disable-next-line` line that is right above the declaration.

These comments stay in the JavaScript file, and Conveyance doesn't mention them:

- a comment on something that the module doesn't export, such as a helper function or a `#private` field
- a comment about the file, with `@module`, `@file`, `@fileoverview`, `@overview`, or `@packageDocumentation`
- a comment that declares a type, with `@typedef`, `@callback`, or `@import`
- a comment that has only types, such as `/** @type {number} */`
- a comment that has only directives for tools, such as `/** @ts-nocheck */`
- a license or copyright notice with a blank line below it
- a comment with code in front of it on its line

## The declaration that a comment goes onto

A comment goes onto the declaration with its name in the declaration file beside the JavaScript file, and never into another file. These [stop the move](../how-to/fix-what-stops-a-move.md#javascript-projects):

- nothing there has the name
- several declarations there have it, as the overloads of a function do
- the declaration has a different comment
- other code starts the line of the declaration
- the declaration has a type from another file, and the comment is on something in that type
- a name in a `{@link}` of the comment means nothing in the declaration file

When the declaration has the same comment already, the comment only leaves the JavaScript file.

## Types and tags that TypeScript checks

Where TypeScript checks a JavaScript file, it uses the types in the file's comments, and [never those in the declaration file beside it](../explanation/types-in-jsdoc-comments.md#why-the-declaration-file-doesnt-help). So a comment with text stops the move there when it also has something that the check can use:

| In a comment with text | In a file that TypeScript checks | In any other file |
| - | - | - |
| Text alone, `@example`, `@deprecated`, `@see`, `@throws`, `@author`, `@public`, or a tag that TypeScript doesn't know | Moves | Moves |
| `@param` or `@returns` without a type | Moves, but `@param` stops when the file uses the function | Moves |
| `@param {number}`, `@returns {number}`, `@type`, `@template`, or any other tag of TypeScript's | Stops the move | Moves |
| A `{@link}` that is the only use of an import, where the settings have `noUnusedLocals` | Stops the move | Moves |

Each of these has TypeScript check a file, as far as Conveyance looks:

- `// @ts-check` at the top of the file. `// @ts-nocheck` there turns the check off.
- `checkJs` in a JSON file of the project that has `jsconfig` or `tsconfig` in its name, for the files that it covers
- `--checkJs` in a script in the project's `package.json`

A settings file that Conveyance can't read whole counts as one that checks every file. That is one that extends a file outside the project, or any `jsconfig` or `tsconfig` file in a folder above the project, up to the top of its Git repository. A settings file in the project with `"checkJs": false` rules that out for its folder.

## TypeScript and Node.js

Conveyance starts Node.js from your `PATH`, and with it the nearest TypeScript, in one of [the versions that it can use](compatibility.md#javascript-projects), that it finds in the project's folder and then in each folder above:

- in `node_modules/typescript`, also through a link that leads elsewhere, as pnpm makes them
- in the table of packages that Yarn's Plug'n'Play writes, in `.pnp.cjs` or `.pnp.data.json`

On macOS and Linux, a TypeScript above the project counts only when you, an administrator, or the owner of the project's folder put it there. On Windows, one at the root of a drive doesn't count.

`conveyance check rdoc` and `conveyance move rdoc` need neither Node.js nor TypeScript.

## What Conveyance doesn't do in JavaScript projects

- It doesn't add a declaration that is missing, or change a type.
- It doesn't move a comment on a parameter, as in `pay(/** How much. */ amount)`, and stops there.
- It doesn't read `.ts` files.
- It doesn't read the `.pnp.cjs` that pnpm writes.
- It doesn't find the comments in what an exported function returns, or on the elements of an exported array.
- It doesn't run the project's code. The project's TypeScript is the one program of the project that runs.
