# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StrayAim
      def initialize(comment, files)
        @hidden = comment.circumstances.hidden
        @definition = DefinedCode.new(files, comment)
      end

      def to_aim
        # Doxygen documents nothing with a comment on a member of a class that it hasn't seen.
        word = @definition.member unless @hidden
        Aim.new(name: Name.new(word:)) if word
      end
    end
  end
end
