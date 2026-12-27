# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Name < Data.define(:file, :text, :within)
      def self.all(texts, **) = texts.map { |text| new(text:, **) }

      def to_s = text

      def in?(owners) = owners.product([".", "#"]).any? { |parts| text.start_with?(parts.join) }

      def plain = with(within: nil)

      def property = with(text: text.delete_prefix("set "))
    end
  end
end
