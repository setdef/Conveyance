# frozen_string_literal: true

module Conveyance
  class Ruby
    class ProgramProof
      # Ruby takes the encoding from a first line such as `# In encoding: UTF-8`.
      READ_BY_RUBY = "has a line in its comment that Ruby takes a setting for the file from, such as its encoding. Put that line in another comment above this one, with a blank line between them, or if it is documentation, write the setting in a comment of its own at the top of the file"

      private_constant :READ_BY_RUBY

      def initialize(sources, comments)
        @before = sources
        @after = sources.revise(Edits.new(comments.map(&:removal)))
        # Such a line is above a file's code, so the file's first comment has it.
        @firsts = comments.sort_by(&:place).uniq { |comment| comment.place.file }
      end

      def problems = @firsts.reject { |comment| same?(comment.place.file) }.map { |comment| comment.problem([READ_BY_RUBY]) }

      private def same?(file) = Program.new(text: @before[file]).same?(Program.new(text: @after[file]))
    end
  end
end
