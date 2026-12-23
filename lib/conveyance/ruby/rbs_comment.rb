# frozen_string_literal: true

module Conveyance
  class Ruby
    class RbsComment < Data.define(:text)
      def lines(margin) = text.gsub(/^(?=.)/, " ").lines(chomp: true).map { |line| "#{margin}##{line}" }
    end
  end
end
