# Conveyance documentation

A doc comment says what callers may rely on. So does a signature, in types. Conveyance moves each doc comment in your code onto the matching declaration in your signature files, and keeps it there, so that the whole contract is in one place:

- In a Ruby project, from the `.rb` files onto the RBS in `sig/`, for the pages that RDoc or YARD builds.
- In a JavaScript project, from the `.js` files onto the `.d.ts` files beside them, where editors and TypeScript read them.

When a comment can't move, Conveyance says why and doesn't change any file.

## Where to start

- **If you haven't used Conveyance yet,** follow a lesson on a small practice project: [Move a gem's comments](tutorials/move-a-gems-comments.md), or [Move a package's comments](tutorials/move-a-packages-comments.md) for JavaScript.
- **If you have a project whose comments you want to move,** [install Conveyance](how-to/install-conveyance.md), and then move the comments of your [Ruby](how-to/move-ruby-comments.md) or [JavaScript](how-to/move-javascript-comments.md) project.
- **If a run stopped with a message,** find it in [How to fix what stops a move](how-to/fix-what-stops-a-move.md).
- **If you wonder whether comments belong in signature files,** read [About doc comments on signatures](explanation/comments-on-signatures.md).

## The four kinds of page

| You want to | Go to | What is there |
| - | - | - |
| Learn Conveyance by using it | [Tutorials](tutorials/README.md) | Lessons to follow from start to end |
| Get something done in your project | [How-to guides](how-to/README.md) | Steps toward one goal, with the choices along the way |
| Check a fact while you work | [Reference](reference/README.md) | Every command, setting, rule, and version |
| Understand why it works as it does | [Explanation](explanation/README.md) | Background to read away from the keyboard |

## Get help

Ask on [the Conveyance forum](https://forum.setdef.com/c/conveyance), also when a page here is wrong. Say which command you ran, what it printed, and what `conveyance --version` prints. Report a vulnerability as the [security policy](../SECURITY.md) says instead. To work on Conveyance itself, start with [CONTRIBUTING.md](../CONTRIBUTING.md).
