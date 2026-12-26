# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocMarkings
      OPENER = /\A#+$/

      CALLS = "call-seq"

      private_constant :OPENER, :CALLS

      def initialize(text, comment)
        @text = text
        @format = comment.format
        @hidden = HiddenSections.new(text: "#{text}\n")
        @included = []
        _said, @directives = QuietComment.parse(text, comment.location.relative_name, comment.line, :ruby) { |file| @included << file and file }
      end

      def misread? = @format != "markdown" || @text.match?(OPENER) || [@hidden, @directives, @included].any?(&:any?)

      def calls = @directives.fetch(CALLS, []).first.to_s

      def unprinted = RbsComment.new(text: [*@hidden, *directives].join("\n")).words

      private def directives = @directives.except(CALLS).map { |name, (parameter, _line)| " :#{name}: #{parameter}".rstrip }
    end
  end
end
