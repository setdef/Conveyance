# frozen_string_literal: true

module Conveyance
  class GivenFlags
    attr_reader :paths

    def initialize(output)
      flags = output.flags
      @values = flags.to_h { |flag, value| [flag.name, value.to_s] }
      @paths = flags.values.flat_map { |value| value.try_as_multi_string.to_a }
    end

    def folder = @values.fetch("project", ".")

    def forms = @values.values_at("as").compact

    def set?(name) = @values.key?(name)
  end
end
