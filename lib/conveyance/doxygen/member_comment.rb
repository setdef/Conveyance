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

      def destination(macros, written)
        name = @joined.name
        call = @code.call
        return Nowhere.below_call(call) if call && call.callee == name.word
        return if @member.local?
        return Nowhere.parameter(name) if @comment.nesting.inside?
        return Nowhere.macro(name) if macros.include?(name)

        declared = @joined.declared
        declared.any? ? Destination.new(name:, statements: written.at(declared, name.word)) : undeclared(name, written)
      end

      private def undeclared(name, written)
        Undeclared.new(name:, code: @code).destination(written) unless @member.kept? || @code.unit_test.function?
      end
    end
  end
end
