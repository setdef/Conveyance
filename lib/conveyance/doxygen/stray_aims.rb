# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayAims
      def initialize(marks, files)
        @marks = marks
        @files = files
      end

      def of(comment)
        return if comment.circumstances.hidden || @marks.include?(comment.mark)

        definition = DefinedCode.new(@files, comment)
        aim(definition) if definition.declares?
      end

      private def aim(definition)
        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        member = definition.member
        Aim.new(name: Name.new(word: member || definition.start), obstacle: (Obstacle.unknown unless member))
      end
    end
  end
end
