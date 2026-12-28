# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Template < Data.define(:parameters)
      # What a parameter is called at the end of its text.
      NAME = /\w+(?=\s*\z)/

      private_constant :NAME

      def numbered(types)
        # A parameter can have another name in each place, and is the same one by its number.
        numbers = parameters.each_with_index.to_h { |parameter, number| [parameter[NAME], number.to_s] }
        types.map { |type| type.gsub(/\w+/) { |word| numbers.fetch(word, word) } }
      end
    end
  end
end
