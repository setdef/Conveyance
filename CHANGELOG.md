# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-26

### Added

- The `conveyance` command moves each RDoc comment in a Ruby project's `lib/` onto the matching declaration in its `sig/`, as Markdown, and removes it from `lib/`. When it can't place every comment, it changes no file, and says which comments and why.
- `conveyance --check` writes nothing, lists what would move, and exits with 1 if anything would, for CI and pre-commit hooks.
- `-C` works on the project in another folder, `-q` prints only why the exit status isn't 0, and `--help` and `--version` print the help and the version.
- The app for Linux on x64 and for macOS on Apple silicon runs on a computer without Ruby.

[Unreleased]: https://github.com/setdef/Conveyance/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Conveyance/releases/tag/v0.1.0
