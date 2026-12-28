# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MemberComment
      def initialize(comment, thing, written)
        @comment = comment
        @thing = thing
        @name = thing.name
        @written = written
      end

      def destination(macros)
        return Nowhere.parameter(@name) if @comment.nesting.inside?
        return Nowhere.macro(@name) if macros.include?(@name)

        @thing.declared.any? ? declared : undeclared
      end

      private def code = @written.below(@comment)

      private def declared = Destination.new(name: @name, statements: @thing.declared.map { |place| @written.at(place, @name.word) })

      private def undeclared
        Undeclared.new(name: @name, code:).destination(@written) unless @thing.record(@comment.file).kept?
      end
    end
  end
end
