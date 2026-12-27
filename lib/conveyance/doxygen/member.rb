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

      def friend? = @traits.kind == "friend"

      def strangeness(file) = (friend? ? 2 : 0) + ((@source == file) ? 0 : 1)

      def shared? = !friend? && !linkage.local?

      def definition? = place.eql?(@whereabouts.body)

      def body = @whereabouts.body&.then { |place| [place, signature.name.word] }
    end
  end
end
