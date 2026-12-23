# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :name, :declaration)
    def to_s = line_from(".")

    def line_from(folder) = "#{comment.place.from(folder)}: #{name} -> #{declaration.place.from(folder)}"

    def objection
      ["its declaration at ", declaration.place, " has a different comment"] unless ["", comment.text].include?(declaration.text)
    end

    def refusal(rival)
      rival.problem(["its declaration at ", declaration.place, " also gets the comment at ", comment.place, ", which is different"]) unless rival.comment.text == comment.text
    end

    def problem(message) = comment.problem(["#{name}: ", *message])
  end
end
