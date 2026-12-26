# frozen_string_literal: true

module Conveyance
  class Ruby
    class Undecided < AsWritten
      def misreading(comments) = Misreading.new(markings: comments.uniq(&:place).map(&:markings).select(&:misread?)).to_s
    end
  end
end
