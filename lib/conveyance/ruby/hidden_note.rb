# frozen_string_literal: true

module Conveyance
  class Ruby
    class HiddenNote < Data.define(:text)
      # What would end the HTML comment before the note does.
      STOP = "-->"

      private_constant :STOP

      def to_s = text.empty? ? "" : "<!--\n#{text.gsub(STOP, '--&gt;')}\n#{STOP}"
    end
  end
end
