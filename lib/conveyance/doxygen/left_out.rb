# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LeftOut
      attr_reader :settings

      def self.in(project)
        files = project.read_tree(NameTree).sources.map(&:first)
        settings = DoxyfileName.nearest(files)
        settings ? [new(root: project.root, files:, settings:)] : []
      end

      def initialize(root:, files:, settings:)
        doxyfile = Doxyfile.new(ProjectFile.new(root:, file: settings).glimpse)
        @files = files
        @settings = settings
        @exclusions = LikelyRuns.new(doxyfile, file: settings, root:).exclusions
        @commented = CommentedFiles.new(root:, vocabulary: Dialect.new(doxyfile).vocabulary)
      end

      def include?(path)
        # The Doxyfile is read wherever it is.
        Steps.of(settings).none?(path) && @exclusions.all? { |exclusion| exclusion.cover?(path) }
      end

      def omission(selection) = Omission.new(settings:, files: @commented.among(@files.select { |file| selection.include?(file) && include?(file) }))
    end
  end
end
