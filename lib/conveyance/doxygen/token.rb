# frozen_string_literal: true

module Conveyance
  class Doxygen
    module Token
      PATTERN = %r{ # A directive has the comments on its lines.
        (?<directive>(?:^|(?<=\*/))[ \t]*\#(?:[^\n"/\\]|"(?:\\.|[^"\\\n])*"?|/(?![*/])|\\.|//(?:\\\n|[^\n])*|/\*.*?(?:\*/|\z))*)
        # A row of stars or slashes in front of a doc comment, or behind one, is a part of it.
        | (?<comment>(?:/\*{3,}/(?=/\*[*!][^*/]))?/\*.*?(?:\*/|\z)
                   # Lines below one another that start alike are one comment.
                   |(?:/{4,}[ \t]*\n[ \t]*)?(?<start>//[/!](?:<|(?![/<])))(?:\\\n|[^\n])*
                    (?:\n[ \t]*(?:/{4,}[ \t]*\n[ \t]*)?\k<start>(?![/<])(?:\\\n|[^\n])*)*
                    (?:\n[ \t]*/{4,}[ \t]*(?=\n[ \t]*(?!//[/!][^/])|\z))?
                   |//(?!/)(?:\\\n|[^\n])*(?:\n[ \t]*/{4,}[ \t]*(?=\n|\z))?
                   |//(?:\\\n|[^\n])*)
        | (?<literal>(?:u8|[uUL])?R"(?<mark>[^\s()\\]{0,16})\(.*?(?:\)\k<mark>"|\z)
                   |(?:u8|[uUL])?(?:"(?:\\.|[^"\\\n])*"?|'(?:\\.|[^'\\\n])*'?)
                   |\d[\w.]*(?:'\w[\w.]*)+
                   |[\\@\#])
        # A comment above such a block isn't on what is in it, unlike one above `extern "C" int a;`.
        | extern\s*"C(?:\+\+)?"\s*\{
        # As much as there is without a sign or a word that code is taken apart at. A table can
        # have a hundred thousand numbers.
        | (?:(?!typedef\b|extern\s*"C(?:\+\+)?"\s*\{)[A-Za-z_]\w*+(?!["'])|\d[\w.]*+(?!')|[^\w\s"'\\@\#(){};/]|/(?![*/])|[^\S\n]++(?!\#)|\n(?![ \t]*\#))+
        | \w+
        | .
      }mx
    end
  end
end
