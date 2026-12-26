# frozen_string_literal: true

module Conveyance
  class Layouts < Data.define(:layouts)
    def root?(path) = layouts.any? { |layout| layout.root?(path) }

    def to_s = layouts.join(", or ")
  end
end
