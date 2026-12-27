# How to move comments from folders other than `lib`

This guide shows you how to tell Conveyance where a Ruby project keeps its code and its signatures, when that isn't `lib` and `sig`. A Rails application is an example, with code in `app` and `lib`.

A project in JavaScript, C, or C++ doesn't need this. Conveyance finds its files wherever they are, and a C or C++ project's headers in whichever folder they are, such as `include`.

## Give the folders of the code

Write them after [`from`](../reference/settings.md#from), in the braces of `rdoc`, in `.config/conveyance/config.kdl`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move {
    rdoc as=markdown {
        from "app" "lib"
    }
}
```
<!-- SPDX-SnippetEnd -->

`from` takes the place of `lib`, so list `lib` too if there is code in it. Folders inside the ones that you list count too. If code is in the project's root itself, the folder is `"."`.

## Give the folders of the signatures

If the signatures aren't in `sig`, or not all of them, write the folders after [`to`](../reference/settings.md#to):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```kdl
move {
    rdoc as=markdown {
        from "app" "lib"
        to "sig" "types"
    }
}
```
<!-- SPDX-SnippetEnd -->

## Match the paths

Conveyance looks for the declaration of what a comment documents at the same path first, without the folder that you listed:

| Comment in | Looks first in |
| - | - |
| `app/models/order.rb` | `sig/models/order.rbs` |
| `lib/shop/till.rb` | `sig/shop/till.rbs` |

If your signature files are named otherwise, that is fine as long as only one file declares each thing. If `sig/app/models/order.rbs` is how you name them, and two files declare an `Order`, a message asks you to [keep one](fix-what-stops-a-move.md#is-declared-at--and--keep-one-of-them).

## Look at the result

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
conveyance check
```
<!-- SPDX-SnippetEnd -->

If the message is that `from has app: No such file or directory`, the folder isn't in the project's root. [A path in the settings](../reference/settings.md#how-conveyance-reads-the-file) always starts there.

If comments that you expect aren't in the list, RDoc may pass over their files. Look in `.document` and in `exclude` in `.rdoc_options`. RDoc also passes over every folder named `test` or `spec`. The reference has [all files that Conveyance passes over](../reference/ruby.md#files).
