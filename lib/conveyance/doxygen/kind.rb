# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Kind
      def label = "doxygen"

      def layout = ProjectLayout.new

      def example = "move { doxygen }"

      def question = "Move the Doxygen comments in C and C++ source files onto the declarations in their headers?"

      def forms = []

      def language(_form, root, _folders = Folders.new) = Doxygen.new(reader: Reader.new(Press.new(Installation.on_path, Scratch.new(root: root.path))))
    end
  end
end
