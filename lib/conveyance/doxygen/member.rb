# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Member
      attr_reader :signature, :linkage, :marks

      def initialize(definition, scope, whereabouts)
        @whereabouts = whereabouts
        @source = whereabouts.source
        @traits = definition.traits
        @marks = definition.marks
        @linkage = Linkage.new(definition, scope, @source)
        @signature = scope.signature(definition, (@source if linkage.local?))
      end

      def place = @whereabouts.place

      def declared = @whereabouts.declared

      def from?(file) = @source == file

      def friend? = @traits.kind == "friend"

      def shared? = !friend? && !linkage.local?

      def definition? = place.eql?(@whereabouts.body)

      def body = [@whereabouts.body, signature.name.word]
    end
  end
end
