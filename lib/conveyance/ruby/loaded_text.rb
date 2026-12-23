# frozen_string_literal: true

module Conveyance
  class Ruby
    class LoadedText < Data.define(:text)
      # RDoc drops an Emacs mode line, then takes what is below it for the top.
      def below = ::RDoc::Parser.remove_modeline(text)

      def gap = text.delete_suffix(below).delete("^\n")

      # A `markup:` near the top can name another language, such as C.
      def for?(parser) = [nil, parser].include?(::RDoc::Parser.use_markup(text))
    end
  end
end
