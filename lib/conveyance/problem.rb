# frozen_string_literal: true

module Conveyance
  class Problem < Data.define(:place, :message)
    def self.about(name, place, parts) = new(place:, message: ["#{name} ", *parts, "."])

    def to_s = line_from(".")

    def line_from(folder)
      # A message can be a list of texts, places, and paths, so that each place
      # and path in it is shown from the same folder as the problem's place.
      parts = message.is_a?(String) ? [message] : message
      "#{place.from(folder)}: #{parts.map { |part| part.is_a?(String) ? part : part.from(folder) }.join}"
    end
  end
end
