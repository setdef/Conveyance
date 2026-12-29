# How to install Conveyance

This guide shows you how to put the `conveyance` command on your computer or in your project. The app has its own Ruby inside. So nothing is compiled, and it runs the same whichever Ruby you have, or without one.

There are builds for macOS on Apple silicon, and for Linux and Windows on x86-64. [Compatibility](../reference/compatibility.md#systems) has the versions of each. On any other computer, [the gem doesn't install](#on-a-computer-without-a-build). Installed, Conveyance takes up about 110 to 135 MB.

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

> [!WARNING]
> On Linux, every computer that runs Bundler in the project needs RubyGems 3.3.21 or later: yours, a colleague's, a CI runner. `gem --version` prints yours. Debian 12, Ubuntu 22.04, and AlmaLinux 9 come with an older one. [Update it](#with-an-older-rubygems-on-linux) before you add the gem, since an older one can break `Gemfile.lock` for everybody without a message.

### With an older RubyGems on Linux

Update RubyGems before anybody runs Bundler in a project that has Conveyance. With the Ruby of Debian 12, Ubuntu 22.04, or AlmaLinux 9:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
sudo gem install rubygems-update --version 3.3.21
sudo "$(command -v update_rubygems)"
```
<!-- SPDX-SnippetEnd -->

With a Ruby from elsewhere, run `gem update --system 3.3.21`. The `gem` of Debian and Ubuntu refuses that command.

If you can't update RubyGems, [install the gem for yourself](#for-yourself-with-rubygems), and leave it out of the `Gemfile`.

### Repair a `Gemfile.lock`

An older RubyGems reads `x86_64-linux-gnu` in `Gemfile.lock` as `x86_64-linux`, a gem that doesn't exist. `bundle add` and `bundle install` then fail. Or `bundle install` passes, and writes the wrong name into `Gemfile.lock` the next time, so that it fails for everybody else.

The name is wrong when `Gemfile.lock` lists `conveyance (0.2.8-x86_64-linux)`, or a later version, without `-gnu` at the end. To put it right:

1. On a computer whose RubyGems is 3.3.21 or later, such as one with Ruby 3.4 or later, run this in the project:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   bundle remove conveyance
   bundle add conveyance --group development
   ```
   <!-- SPDX-SnippetEnd -->

2. Commit `Gemfile` and `Gemfile.lock`.

3. On each computer with an older RubyGems, uninstall what it installed under the wrong name, in the project's folder:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   folder=$(bundle info conveyance --path)
   sudo gem uninstall conveyance --all --executables --install-dir "${folder%/gems/*}"
   ```
   <!-- SPDX-SnippetEnd -->

   If you leave this out, a later `bundle update conveyance` can bring the wrong name back.

4. [Update RubyGems](#with-an-older-rubygems-on-linux) there, get the repaired files, and run `bundle install`.

## In a C or C++ project

Conveyance reads C and C++ comments with [Doxygen](https://www.doxygen.nl/) 1.9.1 or later. If `doxygen --version` doesn't print one, install it with your package manager:

| System | Command |
| - | - |
| macOS, with [Homebrew](https://brew.sh/) | `brew install doxygen` |
| Debian or Ubuntu | `sudo apt install doxygen` |

On Windows, or when your package manager has an older one, get the `.zip` or tarball from [Doxygen's download page](https://www.doxygen.nl/download.html), unpack it, and add the folder that has the `doxygen` program to your `PATH`.

Conveyance itself needs nothing else, and no entry in your build files. Take whichever of these ways fits the tools that you have: [mise](#for-yourself-with-mise), [RubyGems](#for-yourself-with-rubygems), or [an archive](#from-an-archive). If you have Node.js, `npx @setdef/conveyance` runs it without an install.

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

It takes RubyGems 3.2 or later, which comes with Ruby 3.0 and later. `gem --version` prints yours. The Ruby that comes with macOS is older, and its `gem` can't install Conveyance. Use another Ruby there, or one of the other ways on this page.

On Windows, RubyGems starts the command through a batch file, which changes the characters `&`, `|`, `<`, `>`, `^`, `%`, and quotes in what you type after it. If a path has one of these, run the command from Git Bash, which doesn't go through that file.

### On a computer without a build

On a computer that there is no build for, such as a Mac with an Intel processor, `gem install conveyance` and `bundle install` stop and install no command. Among what RubyGems prints, you read this, with your version and platform:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
conveyance 1.0.1 wasn't installed. This gem is for computers that conveyance has no build for, and has no app in it.

This computer's platform is x86_64-darwin. To list the platforms that conveyance has builds for, run this ("ruby" in the list is this gem):

    gem list --remote --exact conveyance

If x86_64-darwin is in the list, run these in your project, whose Gemfile.lock lacks it:

    bundle lock --add-platform x86_64-darwin
    bundle install

If it isn't, conveyance can't be installed on this computer.
```
<!-- SPDX-SnippetEnd -->

On Windows with a Ruby from RubyInstaller and without MSYS2, you can read `MSYS2 could not be found` instead. Installing MSYS2 doesn't help, since there is no build for that computer.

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

The [changelog](../../CHANGELOG.md) says what changed. `conveyance --version` prints the version that you have. After an update, run `conveyance check`, since a minor release [can move comments that the one before it left alone](../reference/command.md#when-a-comment-cant-move).

| Installed with | Get the newest version with |
| - | - |
| npm | `npm install --save-dev @setdef/conveyance@latest` |
| pnpm | `pnpm add --save-dev @setdef/conveyance@latest` |
| Yarn | `yarn add --dev @setdef/conveyance@latest` |
| Bundler | `bundle update conveyance`, once the range in the `Gemfile` has that version |
| RubyGems | `gem update conveyance` |
| mise | `mise upgrade` |
| An archive | The archive of the latest release, in place of the old folder |

> [!WARNING]
> `npm update`, `pnpm update`, and Yarn 1's `yarn upgrade` can leave you on an old version without a word. They stay in the range that `package.json` has, and one from before 1.0.0, such as `^0.2.8`, ends before 0.3.0. The commands in the table write a new range. One such as `^1.0.0` has every 1.x version.

Most versions of Bundler write a range too. If yours is from before 1.0.0, such as `~> 0.2.8`, change it in the `Gemfile`, once:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
gem "conveyance", "~> 1.0", group: :development
```
<!-- SPDX-SnippetEnd -->

From then on, `bundle update conveyance` gets the newest 1.x version, and `Gemfile.lock` keeps everybody on the same one in between.

A version with a higher first number can break something that you rely on. Read the changelog before you change the range for one.

pnpm 11 and mise wait until a release is a day old. pnpm stays on the version that you have until then, without a message.

## What to do next

Move the comments of your [Ruby](move-ruby-comments.md), [JavaScript](move-javascript-comments.md), or [C or C++](move-c-and-cpp-comments.md) project.
