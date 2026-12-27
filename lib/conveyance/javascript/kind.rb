# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Kind
      def label = "jsdoc"

      def layout = PackageLayout.new

      def example = "move { jsdoc }"

      def question = "Move the JSDoc comments in .js files onto the .d.ts files beside them?"

      def forms = []

      def language(_form, root, _folders = Folders.new) = JavaScript.new(reader: Reader.new(TypeScript.new(surroundings: Surroundings.of(root.path)), root: root.path))
    end
  end
end
