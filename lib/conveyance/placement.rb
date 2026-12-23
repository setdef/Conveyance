# frozen_string_literal: true

module Conveyance
  class Placement < Data.define(:comment, :name, :declarations)
    def move = Move.new(comment:, name:, declaration: nearest.fetch(0))

    def problem = comment.problem("#{name}: #{objection}")

    def objection
      return "no signature file declares it" if declarations.empty?
      return move.objection if nearest.any?

      "#{declarations.map(&:place).join(' and ')} declare it, and none of them is in #{comment.home}"
    end

    # The declarations in the comment's home, or in the only file that has any.
    private def nearest
      by_file = declarations.group_by { |declaration| declaration.place.file }
      by_file.fetch(comment.home) { by_file.one? ? declarations : [] }
    end
  end
end
