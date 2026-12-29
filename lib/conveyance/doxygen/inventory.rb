# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Inventory
      attr_reader :files

      def self.of(project)
        inventory = new(project.left)
        NameTree.new(root: project.root, file: Steps::ROOT).read_into(inventory)
        inventory
      end

      def initialize(left)
        @left = left
        @files = Set.new
        @links = {}
      end

      def leaves?(file) = @left.include?(file)

      def add(file) = @files << file

      def link(folder, target)
        @links[folder] = target
      end

      def names(file)
        within = Steps.of(file)
        [file, *@links.filter_map { |link, target| "#{link}/#{file.delete_prefix("#{target}/")}" if within.include?(target) }]
      end
    end
  end
end
