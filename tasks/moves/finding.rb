# frozen_string_literal: true

module Moves
  # Something that a run did and must not do: what +kind+ of fault it is, where,
  # and what a person needs to see of it.
  Finding = Data.define(:kind, :project, :place, :detail) do
    def to_s = "#{project}: #{[place, kind].compact.join(': ')}\n#{detail.gsub(/^(?=.)/, '  ')}"
  end
end
