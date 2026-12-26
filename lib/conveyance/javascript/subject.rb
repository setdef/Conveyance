# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Subject < Data.define(:names, :place, :before, :parameter, :comments)
      def self.from(file, entry, home:)
        entry => { names:, line:, before:, parameter:, comments: }
        found = comments.map { |facts| SourceComment.from(file, facts) }.select(&:documents?)
        new(names: names.map { |text| Name.new(file: home, text:) }, place: Place.new(file:, line:), before:, parameter:, comments: found)
      end

      def declaration = Declaration.new(place:, names:, before:, comments:)

      def findings(home) = comments.map { |comment| parameter ? ParameterFinding.new(name:, comment:) : Finding.new(name:, comment:, addresses: home.addresses(names)) }

      private def name = names.fetch(0)
    end
  end
end
