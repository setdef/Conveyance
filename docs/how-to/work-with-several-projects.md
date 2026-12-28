# How to work in a repository with several projects

This guide shows you how to use Conveyance where gems, packages, or libraries are side by side in one repository.

## Give each project a settings file

Conveyance works on one project at a time, from its root: the folder that has `lib` and `sig`, `package.json`, or [a file such as `CMakeLists.txt`](../reference/c-and-cpp.md#files). Write the settings of each:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init rdoc --as=markdown -C gems/shop
conveyance init jsdoc -C packages/till
conveyance init doxygen -C libraries/drawer
```
<!-- SPDX-SnippetEnd -->

It never looks for settings in the folders above, so one file at the top of the repository doesn't count for the projects in it.

A C or C++ repository often has a `CMakeLists.txt` in every folder, for one project. Write the settings once then, at the top: Conveyance finds the headers of one folder for the source files of another only when both are in the same project.

## Run it for one project

Go to its folder, or stay where you are and name it with [`-C`](../reference/command.md#-c---project):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move -C gems/shop
```
<!-- SPDX-SnippetEnd -->

The paths in the output start from where you are, so your editor can open them. The paths after `--only` start there as well:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check -C gems/shop --only gems/shop/lib/shop/till.rb
```
<!-- SPDX-SnippetEnd -->

## Run it for all projects

A shell loop runs the check in each folder that has settings, and fails when one of them does:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
status=0
for settings in */*/.config/conveyance/config.kdl; do
  conveyance check -C "${settings%/.config/conveyance/config.kdl}" || status=$?
done
exit $status
```
<!-- SPDX-SnippetEnd -->

Save it as a script, such as `bin/check-comments`, since `exit` would close the shell that you type it in.

## Move the comments of several languages in one project

When one folder is a gem and a package at once, or a gem with a library in C, one [settings file](../reference/settings.md) lists each kind:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move {
    rdoc as=markdown
    jsdoc
    doxygen
}
```
<!-- SPDX-SnippetEnd -->

A run is then about every kind, and needs Node.js for `jsdoc` and Doxygen for `doxygen`. In a job that has neither, `conveyance check rdoc` checks the Ruby comments alone. If something stops the comments of another language, `conveyance move rdoc` moves those in Ruby without them.

## Share one TypeScript

Packages of a workspace often have TypeScript at the top of the repository. Conveyance finds it there, in `node_modules` or through Yarn's Plug'n'Play, so the packages don't need their own.

A `tsconfig.json` or `jsconfig.json` at the top can have TypeScript check the JavaScript in every package. Conveyance reads only inside the project, so it can't tell, and stops at comments with types to be safe. ([Why?](../explanation/types-in-jsdoc-comments.md#why-it-can-seem-too-careful)) If TypeScript doesn't check a package's JavaScript, say so in the package's `tsconfig.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{ "compilerOptions": { "checkJs": false } }
```
<!-- SPDX-SnippetEnd -->
