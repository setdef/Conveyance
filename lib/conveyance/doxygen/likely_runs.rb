# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LikelyRuns
      def initialize(doxyfile, file:, root:)
        # People run Doxygen where its settings are, or in the project's root.
        @runs = [File.dirname(file), Steps::ROOT].uniq.map { |folder| RunSettings.new(doxyfile:, start: RunFolder.new(root:, folder:)) }
      end

      def extents(inventory)
        most = @runs.map(&:lead).max
        @runs.select { |run| run.lead == most }.map { |run| Extent.new(Input.new(run), inventory) }
      end
    end
  end
end
