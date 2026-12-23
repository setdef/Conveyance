# frozen_string_literal: true

module Conveyance
  class Ruby
    class Prose < Data.define(:text)
      MARKUP = %r{
        \\                           # an escape
        | `                          # code
        | (?<=\S)\* | \*(?=[\S\v])    # emphasis, unless spaces are around it
        | (?<![[:alnum:]])_ | _(?![[:alnum:]]) # emphasis, unless it is inside a word
        | <(?=[a-z/!])               # HTML
        | \[(?=\^ | [^\]]*\]\()      # a footnote or a link
        | &(?=\#?\w+;)               # an entity
      }xi

      ESCAPES = Hash.new { |_escapes, mark| "\\#{mark}" }.merge("&" => "&amp;").freeze

      private_constant :MARKUP, :ESCAPES

      def to_s = text.gsub(MARKUP) { |mark| ESCAPES[mark] }
    end
  end
end
