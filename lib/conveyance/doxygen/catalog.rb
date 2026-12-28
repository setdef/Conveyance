# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Catalog
      def initialize(paths)
        # Doxygen's settings and pages have these in place of the names that a project
        # gives its files, which could hold anything.
        @files = paths.each_with_index.to_h { |path, number| ["f#{number}#{File.extname(path)}", path] }
      end

      def names(texts) = @files.transform_values { |path| texts.fetch(path) }

      def path(name) = @files[name]

      def place(name, line)
        file = @files[name]
        Place.new(file:, line: Integer(line)) if file && line
      end
    end
  end
end
