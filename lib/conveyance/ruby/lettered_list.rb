# frozen_string_literal: true

module Conveyance
  class Ruby
    class LetteredList < Data.define(:list)
      TYPES = %i[LALPHA UALPHA].freeze

      private_constant :TYPES

      def self.spell_out(parts)
        parts.replace(parts.flat_map { |part| (part.is_a?(::RDoc::Markup::List) && TYPES.include?(part.type)) ? new(list: part).to_a : [part] })
      end

      def to_a = list.items.flat_map { |item| LetteredItem.new(item:).to_a }
    end
  end
end
