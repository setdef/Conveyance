# frozen_string_literal: true

module Conveyance
  class Landing < Data.define(:claim, :declaration)
    def file = declaration.place.file

    def line_from(folder) = "#{claim.place.from(folder)}: #{claim.name} -> #{declaration.place.from(folder)}"

    def objection
      ["has a different comment on its declaration, ", declaration.place, ". Keep one of the two"] unless ["", claim.text].include?(declaration.text)
    end
  end
end
