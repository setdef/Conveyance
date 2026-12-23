# frozen_string_literal: true

module Conveyance
  class Ruby
    class FileChoice
      def initialize(texts:, exclusion:)
        @texts = texts
        @exclusion = exclusion
        @tree = FolderTree.new(texts.keys)
        @reached = Set.new
        go_into("")
      end

      def include?(file) = @reached.include?(file)

      private def go_into(folder)
        # A list can have what is outside its folder, such as the folder RDoc came from.
        steps(folder).each { |path| go_into(path) if @reached.add?(path) }
      end

      private def steps(folder) = chosen_in(folder).reject { |path| @exclusion.cover?(path) }

      private def chosen_in(folder)
        list = @texts["#{folder}.document"]
        # RDoc reads all of a folder that has no list.
        list ? DocumentList.new(folder:, text: list).select(@tree.paths) : @tree.inside(folder)
      end
    end
  end
end
