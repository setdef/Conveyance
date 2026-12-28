# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MemberComment
      def initialize(comment, joined, code)
        @comment = comment
        @joined = joined
        @member = joined.member(comment.file)
        @code = code
      end

      def destination(headers)
        name = @joined.name
        call = @code.call
        return Nowhere.below_call(call) if call && call.callee == name.word
        return if @member.local?
        return Nowhere.parameter(name) if @comment.nesting.inside?
        return Nowhere.macro(name) if headers.macro?(name)

        @joined.declared.any? ? headers.declaring(@joined) : undeclared(name, headers)
      end

      private def undeclared(name, headers)
        return if @member.kept? || @code.unit_test.function?

        @code.call?(name) ? Nowhere.call(MacroCall.new(name:, code: @code.code)) : headers.without(name, @member.text)
      end
    end
  end
end
