# frozen_string_literal: true

module Conveyance
  class Ruby
    module UnopenedFiles
      # RDoc takes a directive with a backslash before it for text.
      INCLUDE = /^#*\s*(?=:include:)/i

      private_constant :INCLUDE

      def parse_comment(text, line, type) = super(text.gsub(INCLUDE) { |mark| "#{mark}\\" }, line, type)
    end
  end
end
