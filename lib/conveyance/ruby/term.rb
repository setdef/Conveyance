# frozen_string_literal: true

module Conveyance
  class Ruby
    class Term < Data.define(:text)
      # RDoc's Markdown takes a line for a term only when it is one word, or when all of
      # it is in one piece of markup.
      STRONG = "**"

      private_constant :STRONG

      def self.mark_all(prefix) = prefix.gsub(/\S.*(?=\n)/) { |term| new(text: term).to_s }

      def to_s = read? ? text : "#{STRONG}#{text.gsub(STRONG, '')}#{STRONG}"

      private def read? = ::RDoc::Markdown.parse("#{text}\n: a\n").parts.map(&:class) == [::RDoc::Markup::List]
    end
  end
end
