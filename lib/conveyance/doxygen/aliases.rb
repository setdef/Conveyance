# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Aliases < Data.define(:texts)
      ALIAS = /([\w-]+)(?:\{.*?\})?=(.*)/m

      COMMAND = /#{Command::START}([\w-]+)/

      private_constant :ALIAS, :COMMAND

      def self.of(values) = new(texts: values.filter_map { |value| value.match(ALIAS)&.captures }.to_h)

      def behind(text)
        # An alias can stand for text with another one in it, but never with itself.
        texts.slice(*text.scan(COMMAND).flatten).flat_map { |name, stands_for| [stands_for, *with(texts: texts.except(name)).behind(stands_for)] }
      end
    end
  end
end
