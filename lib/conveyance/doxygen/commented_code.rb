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

      def undocumented(headers)
        return Nowhere.below_call(call) if call
        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        return headers.home.without(member) if member

        Nowhere.unknown(start) if declares?
      end

      def start = code.text[/[\w:~ ]*/].to_s

      def call_of(name) = (MacroCall.new(name:, code:) if start == name.to_s)

      def member = code.text[MEMBER, 1]

      private def declares? = !code.match?(NOTHING)
    end
  end
end
