# frozen_string_literal: true

module Conveyance
  class Doxygen
    class TightCode < Data.define(:text)
      # A label of a class, or a macro on a line of its own that starts or ends a part of
      # the file. Neither is part of what is below it.
      APART = /\A(?:(?:public|protected|private|signals|Q_SIGNALS)[\w ]*:|(?:\w*_)?(?:BEGIN|START|END|DECLS)(?:_\w*)?)\z/

      # A macro that is all that a line has.
      MACRO = /\A\w*[A-Z]{2}\w*(?:\(.*\))?\z/m

      TYPE = /\A[^{]*\b(?:class|struct|union)\b[^{]*?(\w+)(?: final)?(?::(?!:)[^{]*)?\{\z/

      SPACE = /(?<=\W) | (?=\W)/

      private_constant :APART, :MACRO, :TYPE, :SPACE

      def self.of(code) = new(text: code.split.join(" ").gsub(SPACE, ""))

      def apart? = text.match?(APART)

      def macro? = text.match?(MACRO)

      def type = text[TYPE, 1]

      def in_front_of(other) = with(text: "#{text} #{other.text}")

      def match?(pattern) = text.match?(pattern)

      def parameters(word) = text[Pattern.new(word).head, "parameters"]&.then { |list| Parameters.of(list) }

      def member = text[/\A[^=(]*?((?:\w+(?:<[^<>()]*>)?::)+(?:~?\w+|operator[^\w(]+))\(/, 1]
    end
  end
end
