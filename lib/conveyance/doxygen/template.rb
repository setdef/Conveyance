# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Template < Data.define(:parameters)
      # What a parameter is called at the end of its text.
      NAME = /\w+(?=\s*\z)/

      private_constant :NAME

      def numbered(types)
        # A parameter can have another name in each place, and is the same one by its number.
        names = parameters.map { |parameter| parameter[NAME] }
        types.map { |type| type.gsub(/\w+/) { |word| (names.index(word) || word).to_s } }
      end
    end
  end
end
