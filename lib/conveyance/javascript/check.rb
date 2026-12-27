# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Check < Data.define(:cause)
      # A comment at the top of a file, and not a file by itself.
      DIRECTIVE = "@ts-check"

      REMEDY = "Move the text by hand and leave the rest here, or take out what the check can do without"

      private_constant :DIRECTIVE

      def objection = ["has text in its comment, and also types or tags that TypeScript uses to check this file, because of ", source, ". #{REMEDY}"]

      private def source = (cause == DIRECTIVE) ? DIRECTIVE : Path.new(file: cause)
    end
  end
end
