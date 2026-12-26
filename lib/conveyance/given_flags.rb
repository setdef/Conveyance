# frozen_string_literal: true

module Conveyance
  class GivenFlags
    def initialize(output)
      @values = output.flags.to_h { |flag, value| [flag.name, value.to_s] }
    end

    def folder = @values.fetch("project", ".")

    def form = @values["as"]

    def set?(name) = @values.key?(name)
  end
end
