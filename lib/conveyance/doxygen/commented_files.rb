# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentedFiles < Data.define(:root, :vocabulary)
      def among(files)
        files.select do |file|
          # Only a comment starts like one, and a file can be long, so this ends at the first.
          Lexer.new(ProjectFile.new(root:, file:).glimpse).any? { |part| vocabulary.documentation?(part.text) }
        end
      end
    end
  end
end
