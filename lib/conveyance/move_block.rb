# frozen_string_literal: true

module Conveyance
  class MoveBlock < Data.define(:kinds)
    def to_s
      lines = kinds.map { |name, kind| kind.line(name) }
      lines.one? ? "move { #{lines.join} }" : ["move {", *lines.map { |line| "    #{line}" }, "}"].join("\n")
    end
  end
end
