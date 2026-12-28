# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentedCode < Data.define(:code)
      # The end of a block, or a type that the file only names.
      NOTHING = /\A(?:\}|;|\z|(?:class|struct|union|enum|using)\b[^{(]*;)/

      # A function that is defined outside of its class.
      MEMBER = /\A[^=(]*?((?:\w+(?:<[^<>()]*>)?::)+(?:~?\w+|operator[^\w(]+))\(/

      private_constant :NOTHING, :MEMBER

      def declares? = !code.match?(NOTHING)

      def start = code.text[/\A[\w:~ ]*/].to_s.strip

      def call?(name) = start == name.to_s

      def member = code.text[MEMBER, 1]

      def declared_by(statements, word)
        parameters = code.parameters(word) or return []

        statements.select { |statement| statement.code.parameters(word)&.alike?(parameters) }
      end
    end
  end
end
