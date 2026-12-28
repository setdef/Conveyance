# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Page < Data.define(:compound, :members)
      def self.of(definition, definitions, catalog)
        compound = Compound.new(definition, catalog)
        new(compound:, members: definitions.map { |member| Member.new(member, compound.scope, Whereabouts.new(member.location, catalog)) })
      end
    end
  end
end
