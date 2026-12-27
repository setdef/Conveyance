# How to check doc comments before a commit

This guide shows you how to have Git refuse a commit that has a doc comment in the code. The hook looks only at the files of the commit, so it doesn't stop you for what somebody else left.

The command in each hook is the same, with the files of the commit after [`--only`](../reference/command.md#--only):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check --quiet --only lib/shop/till.rb
```
<!-- SPDX-SnippetEnd -->

`--quiet` leaves out the summary, so a hook that passes prints nothing. When a comment would move, run `conveyance move`, stage both files, and commit again.

Use the hook manager that your project has. If it has none, use a plain Git hook. The examples are for a Ruby project. In another one, change this:

| Project | The command | The endings, for `rb` and `rbs` |
| - | - | - |
| JavaScript | `npx conveyance` | `js`, `jsx`, `mjs`, `cjs`, `d.ts`, `d.mts`, and `d.cts` |
| C or C++ | `conveyance` | Those that your files have, such as `c`, `cpp`, `h`, and `hpp` |

Conveyance reads the whole project to judge one file. In a C or C++ project with hundreds of files, that can take longer than people want to wait for a commit. Run `conveyance check` there to see how long it takes, and if it is too long, [check in CI](check-in-ci.md) alone.

## With pre-commit

Add this to `.pre-commit-config.yaml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
repos:
  - repo: local
    hooks:
      - id: conveyance
        name: Doc comments are on their declarations
        entry: conveyance check --quiet --only
        language: system
        files: \.(rb|rbs)$
        require_serial: true
```
<!-- SPDX-SnippetEnd -->

## With Lefthook

Add this to `lefthook.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
pre-commit:
  jobs:
    - name: doc comments
      glob: "*.{rb,rbs}"
      run: conveyance check --quiet --only {staged_files}
```
<!-- SPDX-SnippetEnd -->

## With lint-staged

Add this to `package.json`. lint-staged puts the files after the command:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "lint-staged": {
    "*.{js,jsx,mjs,cjs,ts,mts,cts}": "conveyance check --quiet --only"
  }
}
```
<!-- SPDX-SnippetEnd -->

## With a plain Git hook

Save this as `.git/hooks/pre-commit`, and make it executable with `chmod +x .git/hooks/pre-commit`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
#!/bin/sh
git diff --cached --name-only --diff-filter=ACMR -z -- '*.rb' '*.rbs' |
  xargs -0 -r conveyance check --quiet --only
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> Conveyance reads the files on disk, and not what you staged. If you run `conveyance move` and forget to stage the result, this hook passes, and the commit has the comment in the code. pre-commit doesn't have this gap, since it sets aside what you haven't staged.

## Check the whole project in CI too

A hook runs only where somebody installed it, and `git commit --no-verify` passes over it. [The CI job](check-in-ci.md) is what the project can count on.
