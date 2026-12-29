# frozen_string_literal: true

require "strscan"

module Conveyance
  class Doxygen
    class Lexer
      include Enumerable

      KINDS = { "directive" => Directive, "literal" => Literal }.freeze

      # Nothing but a blank line or a directive comes next.
      APART = /[ \t]*(?:\n[ \t]*(?:\n|\#|\z)|\z)/

      private_constant :KINDS, :APART

      def initialize(text)
        @scanner = StringScanner.new(text, fixed_anchor: true)
      end

      def each
        while (text = @scanner.scan(Token::PATTERN))
          yield @scanner["comment"] ? remark(text) : kind.new(text:)
        end
      end

      private def remark(text) = Remark.new(gap: Gap.new(text:), apart: !@scanner.match?(APART).nil?)

      private def kind = KINDS.find { |group, _kind| @scanner[group] }&.last || Part
    end
  end
end
