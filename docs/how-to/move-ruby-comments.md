# How to move a Ruby project's comments

This guide shows you how to move the doc comments of a Ruby project from its code onto its RBS signatures, and how to make sure that the documentation still has them.

You need:

- [Conveyance](install-conveyance.md)
- signatures in `sig/` for what your comments document. If the project has none yet, `rbs prototype rb` writes a first version.
- a clean Git working tree, so that you can look at what changed and take it back

If your code isn't in `lib`, or your signatures aren't in `sig`, [choose the folders in the settings](choose-the-folders.md) first. If some of the signatures are generated from the code, [leave those files alone](leave-files-alone.md): the generator writes the signature files again, and what Conveyance put there would be gone.

## 1. Choose a form

Which tool builds your documentation?

| Your pages | Choose |
| - | - |
| RDoc builds them | `markdown` |
| YARD builds them | `written` |
| Nobody builds any, and people read the signature files | `markdown` |

RDoc reads every comment in a signature file as Markdown, so comments in RDoc's markup have to be converted for its pages. YARD reads the comments there in the markup that it reads in the code. [About Markdown and as written](../explanation/markdown-and-as-written.md) says more about the choice, and [the reference](../reference/ruby.md#as-markdown) lists what is converted to what.

## 2. Write it down

In the project's root, run one of these:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init rdoc --as=markdown
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance init rdoc --as=written
```
<!-- SPDX-SnippetEnd -->

It writes `.config/conveyance/config.kdl`. Commit that file, so that everybody's runs move the same comments in the same form.

## 3. See what would move

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

If every line has an arrow, go on with the next step. If lines say what is wrong instead, each says what to do about it, and nothing moves until all of them are gone. [How to fix what stops a move](fix-what-stops-a-move.md) has more about each. In a project with many comments, most are likely to be about one thing: [something that is documented and not declared](fix-what-stops-a-move.md#has-no-declaration-declare-it-in-). If there are too many for one sitting, [move the comments in parts](move-in-parts.md).

To see how the comments of one file will read, move them alone, look, and take it back:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move --only lib/shop/till.rb
git diff
git restore .
```
<!-- SPDX-SnippetEnd -->

## 4. Move the comments

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance move
```
<!-- SPDX-SnippetEnd -->

If a line at the end says that there is text between `#--` and `#++`, read those comments in the signature files. That text was [hidden from the readers of your pages](../explanation/markdown-and-as-written.md#text-that-was-hidden), and might not be meant for them. Take out what nobody should see before you publish.

Look at the change, and run the project's tests and linters:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git diff
```
<!-- SPDX-SnippetEnd -->

If you want it all back, run `git restore .`.

## 5. Build the pages

Your documentation tool has to read signature files. YARD does from 0.9.40, and RDoc from 8.0. A Ruby before 4.1 comes with an earlier RDoc, so add a newer one to the `Gemfile`, and build the pages with `bundle exec rdoc`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
gem "rdoc", ">= 8.0", group: :development
```
<!-- SPDX-SnippetEnd -->

If you build them without Bundler, run `gem install rdoc`. RDoc 8 needs Ruby 3.2 or later. On an older Ruby, [the reference](../reference/compatibility.md#rdoc-before-80) has the earlier versions that do.

> [!WARNING]
> An earlier RDoc or YARD can build pages without the comments that moved, and say nothing. Look for one of them on its page before you publish.

- **RDoc** reads `sig/` when you run `rdoc` without arguments. If you give it files or folders, as in a `Rakefile`, add `sig`.
- **YARD** reads `sig/` when you run `yard doc` without files. If your `.yardopts` lists files, add `sig/**/*.rbs`.

Build the pages, and compare a few of them with the ones from before.

If you publish a gem, its gemspec has to list the signature files twice, since the comments are in them now:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs"]
spec.extra_rdoc_files = Dir["sig/**/*.rbs"]
```
<!-- SPDX-SnippetEnd -->

Without the second line, `ri` shows the methods of the installed gem and none of the comments, because RubyGems documents only `lib` and what `extra_rdoc_files` lists. With it, `ri` shows the comments to people whose RDoc reads signature files, such as the one of Ruby 4.1.

## 6. Commit, and keep the comments there

Commit the move by itself, so that it is easy to review. Then have [your CI](check-in-ci.md) or [a Git hook](check-before-a-commit.md) run `conveyance check`, or the next comment will be in the code again.
