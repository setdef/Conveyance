# frozen_string_literal: true

module Conveyance
  class Doxygen
    class ProjectLayout
      SIGNS = %w[Doxyfile CMakeLists.txt meson.build configure.ac Makefile].freeze

      private_constant :SIGNS

      def root?(path) = SIGNS.any? { |name| File.file?(File.join(path, name)) }

      def narrow(project) = project.without(LeftOut.in(project))

      def read(project) = project.read_tree(SourceTree)

      def to_s = Series.new(items: SIGNS, word: "or").to_a.join
    end
  end
end
