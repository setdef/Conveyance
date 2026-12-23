# frozen_string_literal: true

module Conveyance
  class Route < Data.define(:from, :to)
    def to_s
      Pathname(to).relative_path_from(from).to_s
    rescue ArgumentError
      # Across two drives, Windows has no relative path.
      to
    end
  end
end
