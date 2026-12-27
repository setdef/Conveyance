# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocDirective < Data.define(:name, :parameter, :number)
      # What is in front of a directive on its line.
      START = /\A#*\s*/

      private_constant :START

      def self.last_in(text, &)
        _said, found = QuietComment.parse(text, "", 0, :ruby, &)
        found.map { |name, (parameter, number)| new(name:, parameter: parameter.to_s, number:) }
      end

      def named?(names) = names.include?(name.downcase)

      def escape_in(lines) = lines[number] = lines.fetch(number).sub(START) { |start| "#{start}\\" }

      def to_s = " :#{name}: #{parameter}".rstrip
    end
  end
end
