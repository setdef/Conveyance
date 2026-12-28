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
        return if @member.local?

        name = @joined.name
        return Nowhere.parameter(name) if @comment.nesting.inside?
        return Nowhere.macro(name) if macros.include?(name)

        declared = @joined.declared
        declared.any? ? Destination.new(name:, statements: declared.map { |place| written.at(place, name.word) }) : undeclared(name, written)
      end

      private def undeclared(name, written)
        Undeclared.new(name:, code: @code).destination(written) unless @member.kept? || @code.unit_test.function?
      end
    end
  end
end
