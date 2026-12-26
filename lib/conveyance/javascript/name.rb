# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Name < Data.define(:file, :text)
      def to_s = text
    end
  end
end
