# frozen_string_literal: true

module Conveyance
  class Ruby
    class RbsComment < Data.define(:text, :revealed)
      # RBS has no block comment, so each line of one gets a `#`.
      BLOCK = /=begin.*\n(?<inside>(?:.*\n)*?)=end/

      # RDoc knows the marks of a hidden section only right after the `#`.
      TEXT = /^(?!-{2,}$|\+\+$)(?=.)/

      SHOWN = "RDoc's pages show the text between #-- and #++ of %s, once it is in a signature file"

      private_constant :BLOCK, :TEXT, :SHOWN

      def self.of(comment)
        inside = comment[BLOCK, :inside]
        text = inside ? inside.gsub(TEXT, " ") : comment.gsub(/^[ \t]*#/, "")
        new(text: text.chomp, revealed: HiddenSections.new(text:).any? ? SHOWN : "")
      end

      def self.saying(words) = new(text: words.chomp.gsub(/^(?=.)/, " "), revealed: "")

      def followed_by(line) = with(text: "#{text}\n\n #{line}")

      def words = text.gsub(/^ /, "")

      def lines = text.split("\n", -1)
    end
  end
end
