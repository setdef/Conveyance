# frozen_string_literal: true

module Conveyance
  class Ruby
    class Misreading < Data.define(:markings)
      # RDoc takes a markup that it doesn't know for its own.
      MARKUPS = Hash.new("in RDoc's markup").merge("markdown" => "in Markdown with a directive of RDoc's, a hidden section, or a first line of only ##", "rd" => "in RD", "tomdoc" => "in TomDoc").freeze

      private_constant :MARKUPS

      def to_s = markings.empty? ? "" : "#{Tally.of('doc comment', markings)} to move: #{by_markup}. RDoc reads every comment in a signature file as Markdown, so its pages would show that markup as text#{hidden}"

      private def by_markup = markings.map { |marking| MARKUPS[marking.format] }.tally.map { |markup, number| "#{number} #{markup}" }.join(", ")

      private def hidden
        number = markings.count(&:hidden?)
        ", with the hidden sections of #{number} of them" if number.positive?
      end
    end
  end
end
