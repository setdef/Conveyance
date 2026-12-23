# frozen_string_literal: true

module Conveyance
  class Claims < Data.define(:declaration, :comments)
    def problems = Namesakes.among(comments).values.flat_map(&:problems) + clashes.map { |comment| comment.problem(clash) }

    # Those on other names than the first, since the namesakes have the rest.
    private def clashes = comments.uniq(&:name).reject { |comment| comment.text == first.text }

    private def clash = ["gets a different comment at ", first.place, " for the same declaration, ", declaration.place, ". Make the two the same"]

    private def first = comments.fetch(0)
  end
end
