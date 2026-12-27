# frozen_string_literal: true

module Conveyance
  class Folders < Data.define(:from, :to)
    def initialize(from: [], to: []) = super
  end
end
