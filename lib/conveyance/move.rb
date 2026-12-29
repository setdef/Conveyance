# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :landings)
    def place = comment.place

    def files = [place.file, *landings.map(&:file)]

    def to_s = lines_from(".").join("\n")

    def lines_from(folder) = landings.map { |landing| landing.line_from(folder) }
  end
end
