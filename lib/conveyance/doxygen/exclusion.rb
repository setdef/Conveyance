# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Exclusion
      attr_reader :paths

      def initialize(settings)
        # Doxygen goes by capitals on Linux alone, unless a setting says that they never count.
        @patterns = settings.patterns("EXCLUDE_PATTERNS", fold: settings.switch("CASE_SENSE_NAMES").off?)
        @paths = settings.paths("EXCLUDE")
      end

      def fit?(path) = path != Steps::ROOT && @patterns.fit?(path)

      def cover?(path) = Steps.of(path).any? { |step| paths.include?(step) || fit?(step) }
    end
  end
end
