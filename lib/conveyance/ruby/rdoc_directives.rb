# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocDirectives
      CALLS = "call-seq"

      private_constant :CALLS

      def initialize(text, comment)
        @included = []
        _said, @found = QuietComment.parse(text.gsub(/^#+/, ""), comment.location.relative_name, comment.line, :ruby) { |file| @included << file and file }
      end

      def any? = [@found, @included].any?(&:any?)

      def calls = @found.fetch(CALLS, []).first.to_s

      def to_a = @found.except(CALLS).map { |name, (parameter, _line)| " :#{name}: #{parameter}".rstrip }
    end
  end
end
