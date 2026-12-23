# frozen_string_literal: true

module Conveyance
  class Namesakes < Data.define(:first, :others)
    def self.among(comments)
      shared = comments.uniq.group_by(&:name).reject { |_name, same| same.one? }
      shared.transform_values { |same| new(first: same.fetch(0), others: same.drop(1)) }
    end

    def problems = others.map { |other| other.problem(["has another comment at ", first.place, ". Keep one of the two"]) }
  end
end
