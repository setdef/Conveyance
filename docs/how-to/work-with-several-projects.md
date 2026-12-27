# How to work in a repository with several projects

This guide shows you how to use Conveyance where gems or packages are side by side in one repository.

## Give each project a settings file

Conveyance works on one project at a time, from its root: the folder that has `lib` and `sig`, or `package.json`. Write the settings of each:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init rdoc --as=markdown -C gems/shop
conveyance init jsdoc -C packages/till
```
<!-- SPDX-SnippetEnd -->

It never looks for settings in the folders above, so one file at the top of the repository doesn't count for the projects in it.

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

## Move Ruby and JavaScript comments in one project

When one folder is a gem and a package at once, one [settings file](../reference/settings.md) lists both:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move {
    rdoc as=markdown
    jsdoc
}
```
<!-- SPDX-SnippetEnd -->

A run then moves both kinds or none, and a check needs Node.js. In a job that has no Node.js, `conveyance check rdoc` checks the Ruby comments alone.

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
