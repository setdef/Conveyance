# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Exclusion
      def initialize(settings)
        # Doxygen goes by capitals on Linux alone, unless a setting says that they never count.
        @patterns = settings.patterns("EXCLUDE_PATTERNS", fold: settings.switch("CASE_SENSE_NAMES").off?)
        @paths = settings.paths("EXCLUDE")
      end

      def cover?(path) = Steps.of(path).any? { |step| @paths.include?(step) || fit?(step) }

      private def fit?(step) = step != Steps::ROOT && @patterns.fit?(step)
    end
  end
end
