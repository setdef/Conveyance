# frozen_string_literal: true

module Conveyance
  class Doxygen
    module Token
      PATTERN = %r{ # In the order in which they are tried. A directive has the comments on its lines.
        (?<directive>(?:^|(?<=\*/))[ \t]*\#(?:[^\n"/\\]|"(?:\\.|[^"\\\n])*"?|/(?![*/])|\\.|//(?:\\\n|[^\n])*|/\*.*?(?:\*/|\z))*)
        | (?<comment>//(?:\\\n|[^\n])*|/\*.*?(?:\*/|\z))
        | (?<code>(?:u8|[uUL])?R"(?<mark>[^\s()\\]{0,16})\(.*?(?:\)\k<mark>"|\z)|(?:u8|[uUL])?(?:"(?:\\.|[^"\\\n])*"?|'(?:\\.|[^'\\\n])*'?))
        | (?<code>[A-Za-z_]\w*|\d[\w.]*(?:'\w[\w.]*)*|\n|[^\S\n]+|.)
      }mx
    end
  end
end
