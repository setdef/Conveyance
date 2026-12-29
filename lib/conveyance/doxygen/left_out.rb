# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LeftOut
      attr_reader :settings

      def self.in(project)
        inventory = Inventory.of(project)
        settings = DoxyfileName.nearest(inventory.files)
        settings ? [new(root: project.root, inventory:, settings:)] : []
      end

      def initialize(root:, inventory:, settings:)
        doxyfile = Doxyfile.new(ProjectFile.new(root:, file: settings).glimpse)
        @files = inventory.files
        @settings = settings
        @extents = LikelyRuns.new(doxyfile, file: settings, root:).extents(inventory)
        @commented = CommentedFiles.new(root:, vocabulary: Dialect.new(doxyfile).vocabulary)
      end

      def include?(path)
        # What says all of this is read too.
        Steps.of(settings).none?(path) && @extents.all? { |extent| extent.leave_out?(path) }
      end

      def omission(selection) = Omission.new(settings:, files: @commented.among(@files.select { |file| selection.include?(file) && include?(file) }))
    end
  end
end
