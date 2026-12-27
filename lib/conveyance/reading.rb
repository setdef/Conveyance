# frozen_string_literal: true

module Conveyance
  class Reading < Data.define(:comments, :declarations, :problems, :explained)
    def initialize(explained: [], **) = super
  end
end
