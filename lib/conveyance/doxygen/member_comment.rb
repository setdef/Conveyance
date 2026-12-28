# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MemberComment
      def initialize(comment, joined, written)
        @comment = comment
        @joined = joined
        @member = joined.member(comment.file)
        @name = joined.name
        @written = written
      end

      def destination(macros)
        return if @member.local?
        return Nowhere.parameter(@name) if @comment.nesting.inside?
        return Nowhere.macro(@name) if macros.include?(@name)

        @joined.declared.any? ? declared : undeclared
      end

      private def code = @written.below(@comment)

      private def declared = Destination.new(name: @name, statements: @joined.declared.map { |place| @written.at(place, @name.word) })

      private def undeclared
        Undeclared.new(name: @name, code:).destination(@written) unless @member.kept? || code.unit_test.function?
      end
    end
  end
end
