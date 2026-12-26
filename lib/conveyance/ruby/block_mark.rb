# frozen_string_literal: true

module Conveyance
  class Ruby
    class BlockMark < Data.define(:number, :source)
      # To RDoc, a word with this around it is text.
      EDGE = "\x01"

      FORM = /#{EDGE}(\d+):(\h+)#{EDGE}/

      BREAK = /[\s#{LineEnds::JOINT}]*/

      SPLIT = /#{BREAK}(#{EDGE}[^#{EDGE}]+#{EDGE})#{BREAK}/

      private_constant :EDGE, :FORM, :BREAK, :SPLIT

      def self.pieces(text)
        text.split(SPLIT).reject(&:empty?).flat_map do |piece|
          blocks = all_in(piece).map(&:block)
          blocks.empty? ? [Paragraph.new(text: piece)] : blocks
        end
      end

      def self.all_in(text)
        marks = text.scan(FORM) #: Array[[String, String]]
        marks.map { |number, code| new(number: number.to_i, source: [code].pack("H*").force_encoding(text.encoding)) }
      end

      def block = (source.start_with?("|") ? Table : CodeFence).new(source:)

      def to_s = "#{EDGE}#{number}:#{source.unpack1('H*')}#{EDGE}"
    end
  end
end
