# frozen_string_literal: true

module Conveyance
  class Landing < Data.define(:claim, :declaration)
    def landings = [self]

    def settled? = !problem

    def file = declaration.place.file

    def within?(selection) = selection.include?(file)

    def line_from(folder) = "#{claim.place.from(folder)}: #{claim.name} -> #{declaration.place.from(folder)}"

    def problem
      claim.problem(["has a different comment on its declaration, ", declaration.place, ". Keep one of the two"]) unless ["", claim.text].include?(declaration.text)
    end
  end
end
