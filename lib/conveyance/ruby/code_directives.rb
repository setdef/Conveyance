# frozen_string_literal: true

module Conveyance
  class Ruby
    class CodeDirectives
      SHOWING = %w[startdoc stopdoc enddoc nodoc doc].freeze

      # RDoc starts to read a block comment below this.
      OPENING = /\A(?:=begin.*\n)?/

      private_constant :OPENING

      def initialize(text, names)
        @opening = text[OPENING].to_s
        below = text.delete_prefix(@opening)
        numbers = RdocDirective.last_in(below.gsub(/^[ \t]+(?=#)/, "")) { |file| file }.select { |directive| directive.named?(names) }.map(&:number)
        @found, @others = below.lines.partition.with_index { |_line, number| numbers.include?(number) }
      end

      def to_a = @found

      def rest = @opening + @others.join
    end
  end
end
