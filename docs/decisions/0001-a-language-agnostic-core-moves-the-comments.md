---
status: proposed
date: 2026-12-22
deciders: the agent acting as Conveyance's architect chose the structure, in #10, within the accepted requirements in #5, #6, and #7
---

# A language-agnostic core moves the comments, and each language is an adapter that asks that language's tools

## Context and Problem Statement

Conveyance moves each doc comment from a project's implementation onto the matching declaration in its signature files. Ruby, with RDoc comments and RBS signatures, is the first language (#5). JavaScript with `.d.ts` files (#8) and C with headers (#9) are proposed. What users can rely on doesn't depend on the language: either every comment has a place or nothing is written, the rendered documentation reads the same afterward, an interrupted run loses nothing, and a second run changes nothing. What does depend on it is which comments are doc comments, which declaration each one documents, how a comment is written in a signature file, and how the documentation renders. How should the code be divided between the two?

## Decision Drivers

* Any project can keep its contracts beside its signatures, whatever its language (the Tao of Conveyance).
* Users can rely on the same behavior in every language (#5, #6).
* The language's tools decide which comment documents which declaration, and render the documentation that proves the move (#5, #8, #9).
* Conveyance is written in Ruby and runs with no Ruby installed (#7).
* The project carries as little code as it can (CONTRIBUTING.md).

## Considered Options

1. **A language-agnostic core, and a port with one adapter for each language.** An adapter is Ruby inside Conveyance, and asks its language's tools, in Conveyance's process or by running a program.
2. CrossLint's shape: a language is a plugin, whose helper is written in that language and speaks a line protocol to Conveyance.
3. A mover for Ruby alone, divided when a second language is accepted.
4. A core that reads every language with one parser, such as Tree-sitter, and a table of node names for each language.

## Decision Outcome

Chosen: option 1, because one copy of the code gives users the same behavior in every language, and leaves each question about a language to the tools that answer it.

- **The core** pairs comments with declarations, collects every problem, compares the documentation before and after, and writes the files. Nothing in it is specific to a language, and it doesn't load a language's tools.
- **The port** asks an adapter three things: which files hold the implementation and the signatures, which comments and declarations are in them, and what the documentation says when it is rendered from them. It passes file contents, not paths, so the core compares the documentation before it writes anything.
- **An adapter asks its language's tools.** Ruby's asks RDoc, RBS, and Prism in Conveyance's process, on the Ruby the app carries. An adapter whose tools aren't in Ruby runs them as a program, and the core can't tell the difference.

Option 2 lost because it answers a need Conveyance doesn't have. CrossLint's plugins are open-ended checks that other people write for their projects, so CrossLint's [ADR 0005](https://github.com/setdef/CrossLint/blob/258ec7a/docs/contributors/decisions/0005-crosslint-is-ruby-and-a-plugins-code-may-be-in-any-language.md) lets them use their language and runtime. No requirement asks for languages that other people add to Conveyance, and a manifest and a protocol are surfaces to keep compatible once someone relies on them. The precedent that does apply, asking the language's tools, is in option 1. Option 3 lost because code that pairs, compares, and writes while it reads RDoc and RBS directly would have to be taken apart, with its tests, for the second language. Option 4 lost because a syntax tree doesn't say which comment documents which declaration, or what the documentation says: RDoc, TypeDoc, and Doxygen do. CrossLint gave up Tree-sitter for the same reason.

Confidence: no comparison was run between the options; the reasons are the ones given here. A trial on macOS on ARM showed that RDoc, RBS, and Prism fit inside the app: one that Fledge built with them loaded all three with an empty `PATH`. Unproven: that the port fits a language whose tools run as a program, since Ruby is the only adapter.

### Consequences

* Good, because a fix in the core holds for every language at once.
* Good, because the core's tests use a made-up language, and run without RDoc, RBS, or files.
* Bad, because adding a language means changing Conveyance and releasing it, so nobody can add one for their project alone.
* Bad, because the port was shaped with one language in hand, and the second may change it.
* Bad, because the app carries RDoc, RBS, and Prism, which each Fledge build installs for its platform, and a new RDoc release can change what the adapter relies on.

### Confirmation

The change that accepts this record adds a test that loads the core alone, and fails if that loads RDoc, RBS, or Prism. Steep checks the Ruby adapter against the port's RBS interface.

## More Information

Revisit this decision if people ask to add languages to Conveyance without changing it, which is the need option 2 answers.
