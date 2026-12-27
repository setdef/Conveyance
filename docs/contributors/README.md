# Contributor documentation

These pages are for people and agents who change Conveyance. The rules for a change are in [CONTRIBUTING.md](../../CONTRIBUTING.md).

- [How Conveyance takes a language](design/languages.md): what every language shares, what each one brings, and why they are divided there. Read it before you change how comments are placed or files are written, or add a language.
- [The settings file](design/settings.md): how Conveyance reads what a project moves, and why the rules for the file are in Ruby. Read it before you add a word to the settings.
- [Ruby](design/ruby.md): how comments that RDoc prints move onto RBS signatures, and the behavior of RDoc and RBS that shapes it. Read it before you change anything in `lib/conveyance/ruby/`.
- [JavaScript](design/javascript.md): how JSDoc comments move onto declaration files, and the behavior of TypeScript that shapes it. Read it before you change anything in `lib/conveyance/javascript/`.
- [C and C++](design/c.md): how Doxygen comments move onto headers, what Doxygen gets to read, and why. Read it before you change anything in `lib/conveyance/doxygen/`.
