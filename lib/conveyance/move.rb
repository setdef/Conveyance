# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :name, :declaration)
    def to_s = line_from(".")

    def line_from(folder) = "#{comment.place.from(folder)}: #{name} -> #{declaration.place.from(folder)}"

    def objection
      ["has a different comment on its declaration, ", declaration.place, ". Keep one of the two"] unless ["", comment.text].include?(declaration.text)
    end

    def refusal(rival)
      rival.problem(["gets a different comment at ", comment.place, " for the same declaration, ", declaration.place, ". Make the two the same"]) unless rival.comment.text == comment.text
    end

    def problem(message) = comment.problem(["#{name} ", *message, ", then run conveyance again."])
  end
end
