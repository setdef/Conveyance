# How to check doc comments in CI

This guide shows you how to have a CI job fail when a doc comment is in the code and not on its declaration.

The job runs one command in the project's root:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

It exits with 0 when every comment is on its declaration, with 1 when some would move, and with 2 when there is a problem. ([Exit status](../reference/command.md#exit-status)) It prints the reason, so the log says what to do. A command from npm or RubyGems that can't start Conveyance exits with [126 or 127](../reference/command.md#exit-status). Without a [settings file](../reference/settings.md) in the repository, it doesn't know what to check, and exits with 2.

## GitHub Actions, for a Ruby project

If Conveyance is in the `Gemfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Doc comments
on: [push, pull_request]
jobs:
  comments:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - run: bundle exec conveyance check
```
<!-- SPDX-SnippetEnd -->

If it isn't, leave out `bundler-cache`, and use `gem install conveyance` and `conveyance check` as the last two steps.

## GitHub Actions, for a JavaScript project

Conveyance needs the project's TypeScript, so install the packages first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Doc comments
on: [push, pull_request]
jobs:
  comments:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 24
      - run: npm ci
      - run: npx conveyance check
```
<!-- SPDX-SnippetEnd -->

If Conveyance isn't in `package.json`, use `npx @setdef/conveyance check`.

## GitHub Actions, for a C or C++ project

Conveyance needs Doxygen, and nothing from your build. Node.js is there for `npx`, which downloads Conveyance and runs it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Doc comments
on: [push, pull_request]
jobs:
  comments:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 24
      - run: sudo apt-get update
      - run: sudo apt-get install --yes doxygen
      - run: npx --yes @setdef/conveyance check
```
<!-- SPDX-SnippetEnd -->

That is the newest version each time. To stay on one, write an `@` and the version behind the name.

## Another CI service

Any Linux image on x86-64 will do. Install Conveyance with what the image has, npm or RubyGems, or [unpack the archive](install-conveyance.md#from-an-archive) in an image that has neither. On Alpine, that is the archive for musl. For a C or C++ project, install the image's `doxygen` package too.

In a repository with several projects, [run the check for each](work-with-several-projects.md#run-it-for-all-projects).

## A project with several languages

`conveyance check` checks every kind of comment in the settings, so the job needs what each of them needs: Node.js and TypeScript for `jsdoc`, and Doxygen for `doxygen`. To have a job for each language, name the kind: `conveyance check rdoc` in one job, and `conveyance check doxygen` in another.

## After an update of Conveyance

A minor release [can move comments that the one before it left alone](../reference/command.md#when-a-comment-cant-move), so the job can fail on code that it passed before. Run `conveyance move` with the newer version, and commit what it changes.

To choose when that happens, keep the job on one version. When Conveyance is in the project's `Gemfile.lock` or `package-lock.json`, the job installs the version there until somebody updates it. `gem install conveyance` and `npx @setdef/conveyance` get the newest one, unless you give a version.

## A `Rakefile`

To run the check with your other tasks, add one that fails when the command does:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
desc "Fail when a doc comment in lib/ would move onto its declaration in sig/"
task(:conveyance) { sh "conveyance", "check" }
```
<!-- SPDX-SnippetEnd -->

`rake` prints the command and stops when it exits with anything but 0.
