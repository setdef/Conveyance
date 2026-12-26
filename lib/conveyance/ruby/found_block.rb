# frozen_string_literal: true

module Conveyance
  class Ruby
    class FoundBlock < Data.define(:number, :text, :format)
      # What RDoc's Markdown can have a fence and a table as.
      READ = [[::RDoc::Markup::Verbatim], [::RDoc::Markup::Table]].freeze

      private_constant :READ

      def to_s = (source.whole? && READ.include?(mark.block.parts.map(&:class))) ? "#{source.lead}#{mark}" : text

      private def source = BlockSource.new(text:)

      private def mark
        block = source.to_s
        block = RdTable.new(source: block).to_s if format == "rd" && block.start_with?("|")
        BlockMark.new(number:, source: block)
      end
    end
  end
end
