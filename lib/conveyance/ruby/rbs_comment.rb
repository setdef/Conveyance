# frozen_string_literal: true

module Conveyance
  class Ruby
    class RbsComment < Data.define(:text)
      # RBS has no block comment, so each line of one gets a `#`.
      BLOCK = /=begin.*\n(?<inside>(?:.*\n)*?)=end/

      # RDoc knows the marks of a hidden section only right after the `#`.
      TEXT = /^(?!-{2,}$|\+\+$)(?=.)/

      private_constant :BLOCK, :TEXT

      def self.of(comment)
        inside = comment[BLOCK, :inside]
        new(text: (inside ? inside.gsub(TEXT, " ") : comment.gsub(/^[ \t]*#/, "")).chomp)
      end

      def self.saying(words) = new(text: words.chomp.gsub(/^(?=.)/, " "))

      def words = text.gsub(/^ /, "")

      def lines = text.split("\n", -1)
    end
  end
end
