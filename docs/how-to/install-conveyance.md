# How to install Conveyance

This guide shows you how to put the `conveyance` command on your computer or in your project. The app has its own Ruby inside. So nothing is compiled, and it runs the same whichever Ruby you have, or without one.

There are builds for macOS on Apple silicon, and for Linux and Windows on x86-64. [Compatibility](../reference/compatibility.md#systems) has the versions of each.

## In a JavaScript project

Add the package to the project, so that everybody who works on it has the same version:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm install --save-dev @setdef/conveyance
```
<!-- SPDX-SnippetEnd -->

With pnpm, that is `pnpm add --save-dev @setdef/conveyance`, and with Yarn, `yarn add --dev @setdef/conveyance`. Start the command with `npx`, `pnpm`, or `yarn`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npx conveyance --version
```
<!-- SPDX-SnippetEnd -->

To try Conveyance without adding it, run `npx @setdef/conveyance --version`.

## In a Ruby project

Add the gem to the project's `Gemfile`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
bundle add conveyance --group development
bundle exec conveyance --version
```
<!-- SPDX-SnippetEnd -->

If you work on Linux with a RubyGems before 3.3.21, which `gem --version` prints, `bundle add` fails with "can no longer be found in that source". Debian 12, Ubuntu 22.04, and AlmaLinux 9 come with such a RubyGems. The `Gemfile.lock` that the failed command leaves makes `bundle install` fail too. Bring back the `Gemfile` and `Gemfile.lock` that you had, and then do one of these:

- Update RubyGems with `gem update --system`, and run `bundle add` again.
- [Install the gem for yourself](#for-yourself-with-rubygems) instead, and leave it out of the `Gemfile`.

## For yourself, with RubyGems

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
gem install conveyance
```
<!-- SPDX-SnippetEnd -->

It takes RubyGems 3.2 or later, which comes with Ruby 3.0 and later. `gem --version` prints yours. The Ruby that comes with macOS is older, and its `gem` says that it can't find a valid gem. Use another Ruby there, or one of the other ways on this page.

On Windows, RubyGems starts the command through a batch file, which changes the characters `&`, `|`, `<`, `>`, `^`, `%`, and quotes in what you type after it. If a path has one of these, run the command from Git Bash, which doesn't go through that file.

## For yourself, with mise

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mise use --global 'github:setdef/Conveyance[strip_components=1,bin_path=.]'
```
<!-- SPDX-SnippetEnd -->

The words in brackets tell mise where the command is in the archive. Without them, mise can install Conveyance and not find its command. mise waits until a release is 24 hours old, so for a day it can say that there is no version.

## From an archive

Take this way where there is neither RubyGems nor npm, such as in a container with little else in it.

1. Download the archive for your system, and unpack it:

   | System | Archive |
   | - | - |
   | macOS on Apple silicon | `Conveyance-arm64-darwin.tar.gz` |
   | Linux on x86-64 | `Conveyance-x86_64-linux.tar.gz` |
   | Linux on x86-64 with musl, such as Alpine | `Conveyance-x86_64-linux-musl.tar.gz` |
   | Windows on x86-64 | `Conveyance-x64-mingw-ucrt.zip` |

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   curl --location --remote-name https://github.com/setdef/Conveyance/releases/latest/download/Conveyance-x86_64-linux.tar.gz
   tar -xzf Conveyance-x86_64-linux.tar.gz
   ```
   <!-- SPDX-SnippetEnd -->

   On a Mac, use `curl` as well. macOS doesn't start an app that a browser downloaded unless Apple has checked it, and Apple hasn't checked this one.

2. Run the command in the folder:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   ./Conveyance-x86_64-linux/conveyance --version
   ```
   <!-- SPDX-SnippetEnd -->

3. Put the folder where it can stay, and add it to your `PATH`. The command needs the files beside it, so don't move it out of the folder alone.

To check a download, compare its SHA-256 with the one in `SHA256SUMS`, which each release on GitHub has.

## Get a newer version

The [changelog](../../CHANGELOG.md) says what changed. `conveyance --version` prints the version that you have.

| Installed with | Get the newest version with |
| - | - |
| npm | `npm install --save-dev @setdef/conveyance@latest` |
| pnpm | `pnpm add --save-dev @setdef/conveyance@latest` |
| Yarn | `yarn add --dev @setdef/conveyance@latest` |
| Bundler | `bundle update conveyance`, once the `Gemfile` has no upper limit |
| RubyGems | `gem update conveyance` |
| mise | `mise upgrade` |
| An archive | The archive of the latest release, in place of the old folder |

> [!WARNING]
> `npm update`, `pnpm update`, and Yarn 1's `yarn upgrade` can leave you on an old version without a word. When you add Conveyance 0.2.8, `package.json` gets `^0.2.8`, which ends before 0.3.0, and these commands stay in that range.

Most versions of Bundler write such a range too: `~> 0.2.8`. Take it out of the line in the `Gemfile`, once:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
gem "conveyance", group: :development
```
<!-- SPDX-SnippetEnd -->

From then on, `bundle update conveyance` gets the newest version, and `Gemfile.lock` keeps everybody on the same one in between.

pnpm 11 and mise wait until a release is a day old. pnpm stays on the version that you have until then, without a message.

## What to do next

Move the comments of your [Ruby](move-ruby-comments.md) or [JavaScript](move-javascript-comments.md) project.
