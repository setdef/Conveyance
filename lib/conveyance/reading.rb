# frozen_string_literal: true

module Conveyance
  class Reading < Data.define(:comments, :declarations, :problems, :misreading)
  end
end
