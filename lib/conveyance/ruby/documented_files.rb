# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocumentedFiles
      attr_reader :left_out

      def initialize(texts, exclude)
        choice = FileChoice.new(texts:, exclusion: Exclusion.new(pattern: exclude))
        @left_out = texts.keys.reject { |file| choice.include?(file) }
        # RDoc reads files in the order of their names, and joins what each says
        # about a module in that order.
        @texts = texts.except(*left_out).sort.to_h
      end

      def ending_in(ending) = @texts.select { |file, _text| file.end_with?(ending) }
    end
  end
end
