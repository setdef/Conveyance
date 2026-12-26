# frozen_string_literal: true

module Conveyance
  class Ruby
    class Prose < Data.define(:text)
      # The `<` of a type in YARD's form, such as Array<Integer>. RDoc doesn't
      # take it for HTML.
      TYPE = /(?<=[[:alnum:]])<(?=(?:[A-Z][\w:]*|nil|true|false|self|void)\s*[,<>{(|=])/

      MARKUP = %r{
        \\                           # an escape
        | `                          # code
        | (?<=\S)\* | \*(?=[\S\v])    # emphasis, unless spaces are around it
        | (?<![[:alnum:]])_ | _(?![[:alnum:]]) # emphasis, unless it is inside a word
        | (?!#{TYPE})<(?=[a-z/!])    # HTML
        | \[(?=\^ | [^\]]*\]\()      # a footnote or a link
        | &(?=\#?\w+;)               # an entity
      }xi

      ESCAPES = Hash.new { |_escapes, mark| "\\#{mark}" }.merge("&" => "&amp;").freeze

      private_constant :TYPE, :MARKUP, :ESCAPES

      def to_s = text.gsub(MARKUP) { |mark| ESCAPES[mark] }
    end
  end
end
