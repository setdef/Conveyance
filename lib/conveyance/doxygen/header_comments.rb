# frozen_string_literal: true

module Conveyance
  class Doxygen
    class HeaderComments < Data.define(:documentation)
      def on(statement, name, statements)
        # A header can declare a name twice, as in two branches of an `#if`, so each comment is
        # on the nearest of the `statements` there.
        beside = statements.select { |other| other.file == statement.file }
        there = documentation.comments(name).select { |comment| comment.place.file == statement.file }
        there.select { |comment| beside.min_by { |other| other.distance(comment) } == statement }
      end
    end
  end
end
