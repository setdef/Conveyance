# frozen_string_literal: true

module Conveyance
  class Doxygen
    class UnclosedBrace < Data.define(:file, :line)
      def above(comments)
        return if comments.none? { |comment| comment.last_line >= line }

        raise FileError.about("#{file}:#{line}", "a { has no } in the branches that Conveyance reads, so Doxygen would take the comments below it for part of what it opens. Close it, or list the file under leave in Conveyance's settings")
      end
    end
  end
end
