# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SettingValue < Data.define(:written)
      # Each begins where the one before it ends, so none is in a comment.
      PATTERN = /\G\s*((?:"(?:\\.|[^"\\])*"|[^\s"#])+)/

      private_constant :PATTERN

      def self.all(text) = text.scan(PATTERN).flatten.map { |written| new(written: written.to_s) }

      def to_s = written.start_with?('"') ? written[1...-1].to_s.gsub(/\\(.)/, '\1') : written
    end
  end
end
