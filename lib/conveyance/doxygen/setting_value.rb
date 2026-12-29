# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SettingValue < Data.define(:written)
      QUOTED = /"(?:\\.|[^"\\])*"/

      private_constant :QUOTED

      def self.all(text, commas:)
        between = commas ? '\s,' : '\s'
        # Each begins where the one before it ends, so none is in a comment.
        text.scan(/\G[#{between}]*((?:#{QUOTED}|[^#{between}"#])+)/).flatten.map { |written| new(written: written.to_s) }
      end

      def to_path
        # In a path, only the backslash in front of a quote is no part of it.
        written.delete_prefix('"').delete_suffix('"').gsub('\"', '"')
      end

      def to_s = written.start_with?('"') ? written[1...-1].to_s.gsub(/\\(.)/, '\1') : written
    end
  end
end
