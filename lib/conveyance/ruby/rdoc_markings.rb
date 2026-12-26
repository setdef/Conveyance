# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocMarkings
      IN_SOURCE = "the source of RDoc's pages has the text between #-- and #++ of %s, once it is in a signature file, and ri prints it"

      private_constant :IN_SOURCE

      def initialize(text, comment)
        @opened = text.match?(/\A#+$/)
        @format = comment.format
        @hidden = HiddenSections.new(text: "#{text}\n")
        @directives = RdocDirectives.new(text, comment)
      end

      def misread? = @format != "markdown" || @opened || [@hidden, @directives].any?(&:any?)

      def around(markdown)
        # RDoc prints a call sequence in place of the method's name, above its comment.
        words = [@directives.calls.gsub(/^(?=.)/, "    "), markdown, note].reject(&:empty?).join("\n\n")
        comment = RbsComment.saying(words)
        @hidden.any? ? comment.with(revealed: IN_SOURCE) : comment
      end

      private def note = HiddenNote.new(text: [*@hidden, *@directives].join("\n").gsub(/^ /, "")).to_s
    end
  end
end
