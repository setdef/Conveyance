# frozen_string_literal: true

module Conveyance
  class Ruby
    class Objection < Data.define(:pattern, :wording)
      def to(text)
        found = text.match(pattern)
        format(wording, found.named_captures(symbolize_names: true)) if found
      end
    end
  end
end
