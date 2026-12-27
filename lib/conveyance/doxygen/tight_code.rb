# frozen_string_literal: true

module Conveyance
  class Doxygen
    class TightCode < Data.define(:text)
      # A label of a class, or a macro on a line of its own that starts or ends a part of
      # the file. Neither is part of what is below it.
      APART = /\A(?:(?:public|protected|private|signals|Q_SIGNALS)[\w ]*:|\w*(?:BEGIN|START|END|DECLS)\w*)\z/

      SPACE = /(?<=\W)\s+|\s+(?=\W)/

      private_constant :APART, :SPACE

      def self.of(code) = new(text: code.strip.gsub(SPACE, "").gsub(/\s+/, " "))

      def +(other)
        # Two words need something between them.
        with(text: "#{text} #{other}".sub(/(?:\A|(?<=\W)) (?=\S+\z)| (?=\W+\z)/, ""))
      end

      def apart? = text.match?(APART)

      def match?(pattern) = text.match?(pattern)

      def parameters(word) = text[Pattern.new(word).head, "parameters"]&.then { |list| Parameters.of(list) }

      def member = text[/\A[^=(]*?((?:\w+(?:<[^<>()]*>)?::)+(?:~?\w+|operator[^\w(]+))\(/, 1]
    end
  end
end
