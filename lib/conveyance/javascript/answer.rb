# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Answer < Data.define(:facts)
      def file = facts.fetch(:file)

      def home = PairName.new(file:).home

      def home? = home == file

      def module? = facts.fetch(:module)

      def problems = facts.fetch(:mistakes).map { |mistake| FileProblem.new(spot: Place.new(file:, line: mistake.fetch(:line)), message: "TypeScript can't read this (#{mistake[:message]}). Correct it.") }

      def scope = Scope.new(file:, names: facts.fetch(:scope))

      def subjects = facts.fetch(:entries).map { |entry| Subject.from(file, entry, home:) }

      def leads = facts.fetch(:entries).map { |entry| Lead.from(file, entry, home:) }
    end
  end
end
