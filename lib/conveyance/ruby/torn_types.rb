# frozen_string_literal: true

module Conveyance
  class Ruby
    class TornTypes < Data.define(:text, :staying)
      OBJECTION = "has a type for RBS that would read differently once the documentation is gone. Put the type below the documentation, under a line that is only #--"

      private_constant :OBJECTION

      def to_a = in_comment(text).same?(in_comment(staying.join("\n"))) ? [] : [OBJECTION]

      private def in_comment(comment) = InlineTypes.new(comment:)
    end
  end
end
