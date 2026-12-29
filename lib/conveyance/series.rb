# frozen_string_literal: true

module Conveyance
  class Series < Data.define(:items, :word)
    def self.of_files(files) = new(items: files.map { |file| Path.new(file:) }, word: "or")

    def to_a
      return joined(" #{word} ") if items.size < 3

      joined(", ").insert(-2, "#{word} ")
    end

    private def joined(separator) = items.flat_map { |item| [separator, item] }.drop(1)
  end
end
