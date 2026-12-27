# Compatibility

## Systems

Conveyance is an app with a Ruby of its own, so it runs the same whichever Ruby you have, or without one.

| System | Processor | Versions |
| - | - | - |
| macOS | Apple silicon | macOS 26 or later |
| Linux with glibc | x86-64 | glibc 2.28 or later, such as AlmaLinux 8 |
| Linux with musl | x86-64 | musl 1.2.5 or later, such as Alpine 3.20 |
| Windows | x86-64 | Windows 11, or Windows Server 2025 |

There is no build for a Mac with an Intel processor, or for Linux or Windows on ARM.

## Ruby projects

| Part | Versions |
| - | - |
| Ruby files | The syntax of Ruby 4.1 |
| Comments | As RDoc 8.2 reads them, whichever RDoc the project has |
| Signature files | The syntax of RBS 4.4 |
| Pages built with RDoc | RDoc 8.0 or later. An earlier one doesn't read `.rbs` files, so its pages [lose the comments that moved](../how-to/move-ruby-comments.md#5-build-the-pages). |
| Pages built with YARD | YARD 0.9.40 or later, for the same reason |

## JavaScript projects

| Part | Versions |
| - | - |
| TypeScript | 4.9 to 6.0, and 7.1 or a later 7. TypeScript 7.0 has another API, which Conveyance doesn't use. |
| Node.js, with TypeScript 7 | 20.16 or later |
| Node.js, with an earlier TypeScript | 18 or later |
| Yarn's Plug'n'Play | With TypeScript up to 6 as Yarn installs it. TypeScript 7 has to be unplugged: `yarn unplug --all typescript`. |

A project that moves only [`rdoc` comments](ruby.md) needs none of these.

## Installers

| [Installer](../how-to/install-conveyance.md) | Versions |
| - | - |
| RubyGems | 3.2 or later. On Linux with musl, 3.3.21 or later. |
| Bundler, on Linux | With RubyGems 3.3.21 or later |

## Versions of Conveyance

Versions follow [Semantic Versioning](https://semver.org/). A fix ships in a new release, and no earlier release is promised one. The [changelog](../../CHANGELOG.md) lists what each release changed.
