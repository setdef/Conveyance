# frozen_string_literal: true

module Conveyance
  class Place < Data.define(:file, :line)
    include Comparable

    def <=>(other) = [file, line] <=> [other.file, other.line]

    def to_s = "#{file}:#{line}"
  end
end
