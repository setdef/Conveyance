# The settings file

How Conveyance reads what a project moves from `.config/conveyance/config.kdl`, and combines it with the command line. The behavior of ferro-kdl described here was seen by running ferro-kdl 0.6.0.

## How a run learns what moves

The command line says what one run is about, and the settings what every run is about. `Choice` takes the two and makes the planning of the run, with a language for each kind that moves. What the command line gives counts in place of the settings, for the kinds and for the form of each, and only `Choice` has that rule. A project without a settings file has `NoSettings`, which has nothing to add to the command line. So the rest of the run never asks where an answer came from.

Conveyance reads the settings before it reads the project, since a mistake in them stops the run whatever the command line gives. A run that passed over a mistake could report that all is well while a comment that the project meant to move stays.

## Why the rules are in Ruby

`conveyance.schema.kdl` describes the file for people, and `Settings::RULE` has the same words and values for Conveyance. A test turns the schema into rules and compares them, so neither can change alone. The remedies are in the rules only, since they are for a file with a mistake. The other ways that were weighed:

- **Check a file against the schema at run time.** ferro-kdl can't do that. Conveyance would need a reader of the KDL Schema language, which is more code than the rules that the reader would make, and which could pass over a part of the schema that it doesn't know. In the test, such a part is a failure.
- **Have ferro-kdl read the file into a Ruby type,** with `Ferro::Kdl::De`. It skips a name that the type doesn't have, and Conveyance has to refuse one.

## Adding a word

Add it to the schema and to `Settings::RULE` in one commit. There, its rule has everything that a message says about it: what can be in it, what is wrong when it is there twice, and in `remedy`, how to write it where it goes. `SettingsStray` looks for the remedy in the whole of `Settings::RULE`, since the rule for the wrong place doesn't have the word. A word without one gets a list of what the place can have.

`MoveBlock`, which `init` writes a file with, has what `init` can choose: each kind with its form, and with braces on lines of their own when there are several. The rules have only what the schema uses: a node that can be there once, the nodes in it, a node with nothing in it, a node whose arguments are folders, one whose arguments are files and folders, and a property that has to be there and has a list of values. For anything else, extend the rules and the test that reads the schema.

What a word means for a run is in one of two objects. `Settings.parse` reads `move` and `leave`. `KindSettings` reads what the file says about one kind, and writes it for `init`. So a word at the top of the file goes into the first, and a word for a kind into the second.

## Traps

- **KDL counts the last of two properties with one name.** `rdoc as=written as=markdown` is valid KDL, and `KdlNode#get` answers `markdown`. Conveyance goes through the entries of the node instead, so that it finds both.
- **A type annotation, such as `(date)` in `as=(date)markdown`, isn't in the value that ferro-kdl gives.** Conveyance puts it back in front, so that the word is none of those that the rules have.
- **A link that leads nowhere is a settings file that can't be read.** `File.exist?` says that nothing is there, and a run would go on without the settings.
