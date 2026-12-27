# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Elsewhere < ByHand
      def objections
        owner = declarations.fetch(0).place
        [["has no declaration in ", Path.new(file: owner.file), ", since the type at ", owner, " is from another file. Move the comment by hand to where that type declares it, or start it with /* to keep it here"]]
      end
    end
  end
end
