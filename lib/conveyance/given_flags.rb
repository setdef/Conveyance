# frozen_string_literal: true

module Conveyance
  class GivenFlags
    def initialize(output)
      @values = output.flags.transform_keys(&:name)
    end

    def folder = @values.fetch("project", ".").to_s

    def paths = list("only")

    def forms(kinds) = GivenForms.new(kinds:, values: list("as"))

    def words(kinds) = CommandText.new(kinds:, forms: forms(kinds).by_kind, folder:, paths:)

    def set?(name) = @values.key?(name)

    # Its to_s would quote each value for a shell.
    private def list(name) = @values[name]&.try_as_multi_string.to_a
  end
end
