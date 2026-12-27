# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Catalog
      attr_reader :files

      def initialize(paths)
        # Doxygen's settings and pages have these in place of the names that a project
        # gives its files, which could hold anything.
        # A disk gives them in any order, and a message is the same on each with this one.
        @files = paths.sort.each_with_index.to_h { |path, number| ["f#{number}#{File.extname(path)}", path] }
      end

      def path(name) = @files[name]

      def place(name, line)
        file = @files[name]
        Place.new(file:, line: Integer(line)) if file && line
      end
    end
  end
end
