# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocDirective < Data.define(:name, :parameter, :number)
      def self.last_in(text, &)
        # RDoc takes a file's name only for its warnings, which QuietComment drops,
        # so any name does.
        _said, found = QuietComment.parse(text, name, 0, :ruby, &)
        found.map { |name, (parameter, number)| new(name:, parameter: parameter.to_s, number:) }
      end

      def named?(names) = names.include?(name.downcase)

      def escape_in(lines) = lines[number] = "\\#{lines.fetch(number)}"

      def to_s = " :#{name}: #{parameter}".rstrip
    end
  end
end
