# frozen_string_literal: true

module Conveyance
  class UnreadFile < Data.define(:file, :text, :problem)
    def told_by(given) = with(problem: problem.told_by(given))

    def mentions?(words)
      # In UTF-16, there is a zero byte beside each letter.
      text.nil? || words.all? { |word| text.b.delete("\0").include?(word) }
    end
  end
end
