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

      def to_s
        # Doxygen takes out only the backslash in front of a quote, and keeps every other one, so
        # that "part=\defgroup" stands for the command.
        written.delete_prefix('"').delete_suffix('"').gsub('\"', '"')
      end
    end
  end
end
