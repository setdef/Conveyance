# frozen_string_literal: true

module Conveyance
  class Placement < Data.define(:comment, :name, :declarations)
    def move = Move.new(comment:, name:, declaration: nearest.fetch(0))

    def problem = comment.problem(["#{name}: ", *objection.to_a])

    def objection
      return ["no signature file declares it"] if declarations.empty?
      return move.objection if nearest.any?

      listed = declarations.flat_map { |declaration| [" and ", declaration.place] }.drop(1)
      [*listed, " declare it, and none of them is in ", Path.new(file: comment.home)]
    end

    # The declarations in the comment's home, or in the only file that has any.
    private def nearest
      by_file = declarations.group_by { |declaration| declaration.place.file }
      by_file.fetch(comment.home) { by_file.one? ? declarations : [] }
    end
  end
end
