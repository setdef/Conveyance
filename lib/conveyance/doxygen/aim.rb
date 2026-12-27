# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Aim < Data.define(:name, :statements, :obstacle)
      def initialize(name:, statements: [], obstacle: nil) = super

      def counted?
        # A comment on a parameter has the name of its function, and is no rival of the one
        # on that.
        !obstacle || obstacle.counted
      end

      def nearest(homes)
        at_home = statements.select { |statement| homes.include?(statement.file) }
        at_home.empty? ? statements : at_home
      end
    end
  end
end
