# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Template < Data.define(:parameters)
      # What a parameter is called at the end of its text.
      NAME = /\w+(?=\s*\z)/

      private_constant :NAME

      def numbered(types)
        # A parameter can have another name in each place, and is the same one by its number.
        numbers = parameters.map { |parameter| parameter[NAME] }.each_with_index.to_h
        types.map { |type| type.gsub(/\w+/) { |word| numbers.fetch(word, word).to_s } }
      end
    end
  end
end
