# frozen_string_literal: true

module Conveyance
  class Ruby
    class FolderTree
      attr_reader :paths

      def initialize(files)
        @paths = files.flat_map { |file| [file, *folders_around(file)] }.uniq
        @by_folder = @paths.group_by { |path| path[%r{.*/(?=.)}].to_s }
      end

      def inside(folder) = @by_folder.fetch(folder, [])

      private def folders_around(file) = Pathname(file).dirname.descend.map { |folder| "#{folder}/" }
    end
  end
end
