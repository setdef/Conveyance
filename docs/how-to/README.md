# How-to guides

Each guide has the steps toward one goal in your project. They assume that you know your language, its signature files, and Git.

## Move the comments

- [How to install Conveyance](install-conveyance.md): with RubyGems, Bundler, npm, pnpm, Yarn, or mise, or from an archive, and Doxygen beside it for C and C++.
- [How to move a Ruby project's comments](move-ruby-comments.md): choose a form for RDoc or YARD, move, and look at the pages.
- [How to move a JavaScript project's comments](move-javascript-comments.md): get TypeScript ready, move, and publish the declaration files.
- [How to move a C or C++ project's comments](move-c-and-cpp-comments.md): say what your macros stand for, move, and look at the pages.
- [How to fix what stops a move](fix-what-stops-a-move.md): what each message means, and what to change.

## Fit Conveyance to your project

- [How to move comments from folders other than `lib`](choose-the-folders.md): for a Rails application, or signatures outside `sig`.
- [How to leave files alone](leave-files-alone.md): for vendored code and generated signature files.
- [How to move a large project's comments in parts](move-in-parts.md): a folder at a time, over days if need be.
- [How to move all of a project's comments or none](move-all-or-none.md): for a script that runs the move.
- [How to work in a repository with several projects](work-with-several-projects.md): gems, packages, or libraries side by side.

## Keep the comments there

- [How to check doc comments in CI](check-in-ci.md): fail a build when a comment is in the implementation.
- [How to check doc comments before a commit](check-before-a-commit.md): the same in a Git hook, for the files of the commit.
