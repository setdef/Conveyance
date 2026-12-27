# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SafeValues < Data.define(:values)
      # What could start a comment, a command, or another setting, or take the place of a
      # variable or of a word that a build fills in.
      UNSAFE = %r{[\\@"\n]|/[/*]|\$\(}

      private_constant :UNSAFE

      def to_s = values.grep_v(UNSAFE).map { |value| %("#{value}") }.join(" ")
    end
  end
end
