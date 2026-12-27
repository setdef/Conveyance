# frozen_string_literal: true

module Conveyance
  class Folders < Data.define(:from, :to)
    def initialize(from: [], to: []) = super

    def given = to.to_h { [it, "to"] }.merge(from.to_h { [it, "from"] })
  end
end
