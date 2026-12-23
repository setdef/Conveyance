# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :declaration)
    def files = [comment.place.file, declaration.place.file]

    def to_s = line_from(".")

    def line_from(folder) = "#{comment.place.from(folder)}: #{comment.name} -> #{declaration.place.from(folder)}"

    def objection
      ["has a different comment on its declaration, ", declaration.place, ". Keep one of the two"] unless ["", comment.text].include?(declaration.text)
    end
  end
end
