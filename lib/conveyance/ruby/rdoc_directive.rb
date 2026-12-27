# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocDirective < Data.define(:name, :parameter, :number)
      def self.last_in(text, &)
        # There is no file to name: the text is one comment's.
        _said, found = QuietComment.parse(text, nil, 0, :ruby, &)
        found.map { |name, (parameter, number)| new(name:, parameter: parameter.to_s, number:) }
      end

      def named?(names) = names.include?(name.downcase)

      def escape_in(lines) = lines[number] = "\\#{lines.fetch(number)}"

      def to_s = " :#{name}: #{parameter}".rstrip
    end
  end
end
