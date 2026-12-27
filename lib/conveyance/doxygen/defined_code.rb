# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DefinedCode
      # The end of a block, or a type that the file only names.
      NOTHING = /\A(?:\}|;|\z|(?:class|struct|union|enum|using)\b[^{(]*;)/

      private_constant :NOTHING

      def initialize(files, comment)
        @code = files.statements(comment.place.file).below(comment.last_line)&.code || TightCode.new(text: "")
      end

      def member = @code.member

      def start = @code.text[/\A[\w:~ ]*/].to_s.strip

      def call?(name)
        # A function has a type in front of its name.
        start == name
      end

      def declares? = !@code.match?(NOTHING)

      def declared_by(statements, word)
        parameters = @code.parameters(word) or return []
        statements.select { |statement| statement.code.parameters(word)&.alike?(parameters) }
      end
    end
  end
end
