# frozen_string_literal: true

module Conveyance
  class Ruby
    class HiddenSections < Data.define(:text)
      SECTION = /^-{2,}\n(?<inside>(?:.*\n)*?)(?:\+\+$|\z)/

      private_constant :SECTION

      def any? = text.match?(SECTION)

      def to_a = text.gsub(SECTION).map { |section| section[SECTION, :inside].to_s.chomp }
    end
  end
end
