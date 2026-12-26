# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocMarkings
      attr_reader :format

      def initialize(text, comment)
        @opened = text.match?(/\A#+$/)
        @format = comment.format
        @hidden = HiddenSections.new(text: "#{text}\n")
        @directives = RdocDirectives.new(text, comment)
      end

      def misread? = format != "markdown" || @opened || hidden? || @directives.any?

      def hidden? = @hidden.any?

      def around(markdown)
        # RDoc prints a call sequence in place of the method's name, above its comment.
        [@directives.calls.gsub(/^(?=.)/, "    "), markdown, note].reject(&:empty?).join("\n\n")
      end

      private def note = HiddenNote.new(text: RbsComment.new(text: [*@hidden, *@directives].join("\n")).words).to_s
    end
  end
end
