# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Home < Data.define(:headers)
      def without(name) = Destination.new(name:, statements: [])

      def to_a = ["in ", *Series.new(items: headers.map { |file| Path.new(file:) }, word: "or").to_a]

      def nearest(found)
        at_home = found.select { |one| headers.include?(one.file) }
        at_home.empty? ? found : at_home
      end
    end
  end
end
