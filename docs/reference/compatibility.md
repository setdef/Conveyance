# Compatibility

## Systems

Conveyance is an app with a Ruby of its own, so it runs the same whichever Ruby you have, or without one.

| System | Processor | Versions |
| - | - | - |
| macOS | Apple silicon | macOS 26 or later |
| Linux with glibc | x86-64 | glibc 2.28 or later, such as AlmaLinux 8 |
| Linux with musl | x86-64 | musl 1.2.5 or later, such as Alpine 3.20 |
| Windows | x86-64 | Windows 11, or Windows Server 2025 |

There is no build for a Mac with an Intel processor, or for Linux or Windows on ARM. There, `gem install conveyance` [stops and says so](../how-to/install-conveyance.md#on-a-computer-without-a-build), and so does `bundle install` in a project that has Conveyance. `conveyance` from npm [exits with 127](command.md#exit-status).

## Ruby projects

| Part | Versions |
| - | - |
| Ruby files | The syntax of Ruby 4.1 |
| Comments | As RDoc 8.2 reads them, whichever RDoc the project has |
| Signature files | The syntax of RBS 4.4 |
| Pages built with RDoc | RDoc 8.0 or later, which needs Ruby 3.2 or later. [Some earlier ones](#rdoc-before-80) can do. |
| Pages built with YARD | YARD 0.9.40 or later. The pages of an earlier one lose the comments that moved. |

### RDoc before 8.0

RDoc reads `.rbs` files by itself from 8.0. An earlier RDoc reads them only through a plugin in the [`rbs` gem](https://rubygems.org/gems/rbs), when the two versions fit each other:

| RDoc | `rbs` gem | The pages |
| - | - | - |
| 6.16 to 7.2 | 3.10 or 4.4 | Have the comments that moved. RBS 4.4 warns that its plugin is deprecated. |
| 6.10 to 6.15 | 3.10 or 4.4 | Lose the comments |
| 6.6, of Ruby 3.3 | 3.4, of Ruby 3.3 | Have the comments |
| 6.4, of Ruby 3.1 | 2.7, of Ruby 3.1 | Have the comments |
| 6.14, of Ruby 3.4 | 3.8, of Ruby 3.4 | Aren't written: `rdoc` stops with an error |
| 6.3 or 6.5, of Ruby 3.0 or 3.2 | 1.4 or 2.8, of the same Ruby | Lose the comments |
| Any before 8.0 | None | Lose the comments |

Under `bundle exec`, the `rbs` gem counts only when `Gemfile.lock` lists it.

> [!WARNING]
> When pages lose the comments, `rdoc` exits with 0 and doesn't mention it.

## JavaScript projects

| Part | Versions |
| - | - |
| TypeScript | 4.9 to 6.0, and 7.1 or a later 7. TypeScript 7.0 has another API, which Conveyance doesn't use. |
| Node.js, with TypeScript 7 | 20.16 or later |
| Node.js, with an earlier TypeScript | 18 or later |
| Yarn's Plug'n'Play | With TypeScript up to 6 as Yarn installs it. TypeScript 7 has to be unplugged: `yarn unplug --all typescript`. |

A project that doesn't move [`jsdoc` comments](javascript.md) needs none of these.

## C and C++ projects

| Part | Versions |
| - | - |
| Doxygen | 1.9.1 or later, such as the one in Debian 12 or Ubuntu 22.04 |
| C and C++ code | What your Doxygen can read |
| Pages built with Doxygen | Any version, when it reads the headers |

A project that doesn't move `doxygen` comments doesn't need Doxygen.

## Installers

| [Installer](../how-to/install-conveyance.md) | Versions |
| - | - |
| RubyGems, for `gem install` | 3.2 or later. On Linux with musl, 3.3.21 or later. |
| Bundler, on Linux | With [RubyGems 3.3.21 or later](../how-to/install-conveyance.md#with-an-older-rubygems-on-linux), on every computer that runs Bundler in the project |

## Versions of Conveyance

Versions follow [Semantic Versioning](https://semver.org/). Which comments move, and what happens to the others when one can't, is [open to change in a minor release](command.md#when-a-comment-cant-move). A fix ships in a new release, and no earlier release is promised one. The [changelog](../../CHANGELOG.md) lists what each release changed.
