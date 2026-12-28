# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentedCode < Data.define(:code, :unity, :call)
      # The end of a block, or a type that the file only names.
      NOTHING = /\A(?:\}|;|\z|(?:class|struct|union|enum|using)\b[^{(]*;)/

      # A function that is defined outside of its class.
      MEMBER = /\A[^=(]*?((?:\w+(?:<[^<>()]*>)?::)+(?:~?\w+|operator[^\w(]+))\(/

      private_constant :NOTHING, :MEMBER

      def unit_test = UnitTest.new(code:, unity:)

      def declares? = !code.match?(NOTHING)

      def start = code.text[/[\w:~ ]*/].to_s

      def call_of(name) = (MacroCall.new(name:, code:) if start == name.to_s)

      def member = code.text[MEMBER, 1]
    end
  end
end
