# frozen_string_literal: true

module Conveyance
  class Place < Data.define(:file, :line)
    include Comparable

    def self.in_order(things) = things.sort_by.with_index { |thing, index| [thing.place, index] }

    def <=>(other) = [file, line] <=> [other.file, other.line]

    def down(count) = with(line: line + count)

    def from(folder) = with(file: Path.new(file:).from(folder).file)

    def to_s = "#{file}:#{line}"
  end
end
