# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Name < Data.define(:file, :text)
      def to_s = text

      def property = with(text: text.delete_prefix("set "))
    end
  end
end
