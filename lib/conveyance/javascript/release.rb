# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Release < Data.define(:version)
      # 7.0 has another API than 7.1.
      READABLE = [Gem::Requirement.new(">= 4.9", "< 7.a"), Gem::Requirement.new(">= 7.1", "< 8.a")].freeze

      ADVICE = "Conveyance reads jsdoc comments with TypeScript 4.9 to 6.0, or with 7.1 or a later 7. A project that has none of them can add one with its package manager, as in npm install --save-dev typescript@7"

      private_constant :READABLE

      def readable? = READABLE.any? { |versions| versions.satisfied_by?(Gem::Version.new(version)) }

      def to_s = "TypeScript #{version}"
    end
  end
end
