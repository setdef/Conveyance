# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MemberComment
      def initialize(joined, found)
        @joined = joined
        @member = joined.member(found.comment.file)
        @code = found.code
        @headers = found.headers
      end

      def destination
        name = @joined.name
        call = @code.call
        return Nowhere.below_call(call) if call && call.callee == name.word
        return if @joined.local?
        return Nowhere.macro(name) if @headers.macro?(name)

        @joined.declared.any? ? @headers.declaring(@joined) : undeclared(name)
      end

      private def undeclared(name)
        return if @member.kept? || @code.unit_test.function?

        call = @code.call_of(name)
        call ? Nowhere.call(call) : @headers.without(name, @member.text)
      end
    end
  end
end
