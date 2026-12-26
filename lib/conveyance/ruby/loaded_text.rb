# frozen_string_literal: true

module Conveyance
  class Ruby
    class LoadedText < Data.define(:text)
      def below
        # RDoc drops an Emacs mode line, then takes what is below it for the top.
        ::RDoc::Parser.remove_modeline(text)
      end

      def gap = text.delete_suffix(below).delete("^\n")

      def for?(parser)
        # A `markup:` near the top can name another language, such as C.
        [nil, *parser.ancestors].include?(::RDoc::Parser.use_markup(text))
      end
    end
  end
end
