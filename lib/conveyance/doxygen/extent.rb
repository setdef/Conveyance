# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Extent
      def initialize(input, inventory)
        read = inventory.files.select { |file| input.read?(file, inventory.names(file)) }
        @passed = read.flat_map { |file| Steps.of(file) }.to_set
        @exclusion = input.exclusion
        # Pages from the headers alone say nothing about the source files.
        @reaches = read.any?(SourcePath::SOURCE)
      end

      def leave_out?(path) = !@passed.include?(path) && (unread?(path) || @exclusion.cover?(path))

      private def unread?(path)
        # A header takes comments also where Doxygen doesn't read it. People add its folder to
        # INPUT for their pages, and nothing would move otherwise in a project whose INPUT has the
        # source files alone.
        @reaches && path.match?(SourcePath::SOURCE)
      end
    end
  end
end
