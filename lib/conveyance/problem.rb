# frozen_string_literal: true

module Conveyance
  class Problem < Data.define(:place, :message)
    def to_s = "#{place}: #{message}"
  end
end
