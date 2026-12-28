# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Member
      def initialize(definition, scope, whereabouts)
        @definition = definition
        @scope = scope
        @whereabouts = whereabouts
        @linkage = Linkage.new(definition:, scope:, source: whereabouts.source)
      end

      def marks = @definition.marks

      def parameter_marks = @definition.parameter_marks

      def place = @whereabouts.place #: Place

      def local? = @linkage.local?

      def kept? = @linkage.kept?

      def from?(file) = @whereabouts.source == file

      def text = "#{@definition['type']} #{word}#{@definition['argsstring']}"

      def word = @definition["name"]

      def declared = (@definition.kind == "friend" || local?) ? [] : @whereabouts.declared

      def definition? = place.eql?(@whereabouts.body)

      def body = [@whereabouts.body, word]

      def signature
        Signature.new(scope: @scope.to_s, word:, file: (@whereabouts.source if local?), types: @definition.types, qualifiers: @definition.qualifiers)
      end
    end
  end
end
