# frozen_string_literal: true

module Conveyance
  class Place < Data.define(:file, :line)
    include Comparable

    def <=>(other) = [file, line] <=> [other.file, other.line]

    def down(count) = with(line: line + count)

    def from(folder) = with(file: Path.new(file:).from(folder).file)

    def to_s = "#{file}:#{line}"
  end
end
