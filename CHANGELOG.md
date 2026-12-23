# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The `conveyance` command, which moves each RDoc comment in a Ruby project's `lib/` onto the matching declaration in its `sig/`, with `--check` for CI and pre-commit hooks, `-C`, `-q`, `--help`, and `--version`.
