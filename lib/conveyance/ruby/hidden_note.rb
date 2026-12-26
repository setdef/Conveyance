# frozen_string_literal: true

module Conveyance
  class Ruby
    class HiddenNote < Data.define(:text)
      # What ends an HTML comment, for RDoc or for a browser.
      STOP = /(?<=--|--!)>/

      private_constant :STOP

      def to_s = text.empty? ? "" : "<!--\n#{text.gsub(STOP, '&gt;')}\n-->"
    end
  end
end
