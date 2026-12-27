# frozen_string_literal: true

module Conveyance
  class Doxygen
    module Token
      PATTERN = %r{ # In the order in which they are tried. A directive has the comments on its lines.
        (?<directive>(?:^|(?<=\*/))[ \t]*\#(?:[^\n"/\\]|"(?:\\.|[^"\\\n])*"?|/(?![*/])|\\.|//(?:\\\n|[^\n])*|/\*.*?(?:\*/|\z))*)
        # A row of stars or slashes in front of a doc comment, or behind one, is a part of it.
        | (?<comment>(?:/\*{3,}/(?=/\*[*!][^*/]))?/\*.*?(?:\*/|\z)
                   # Lines below one another that start alike are one comment.
                   |(?:/{4,}[ \t]*\n[ \t]*)?(?<start>//[/!](?:<|(?![/<])))(?:\\\n|[^\n])*
                    (?:\n[ \t]*(?:/{4,}[ \t]*\n[ \t]*)?\k<start>(?![/<])(?:\\\n|[^\n])*)*
                    (?:\n[ \t]*/{4,}[ \t]*(?=\n[ \t]*(?!//[/!][^/])|\z))?
                   |//(?!/)(?:\\\n|[^\n])*(?:\n[ \t]*/{4,}[ \t]*(?=\n|\z))?
                   |//(?:\\\n|[^\n])*)
        | (?<code>(?:u8|[uUL])?R"(?<mark>[^\s()\\]{0,16})\(.*?(?:\)\k<mark>"|\z)|(?:u8|[uUL])?(?:"(?:\\.|[^"\\\n])*"?|'(?:\\.|[^'\\\n])*'?))
        | (?<code>[A-Za-z_]\w*|\d[\w.]*(?:'\w[\w.]*)*|\n|[^\S\n]+|.)
      }mx
    end
  end
end
