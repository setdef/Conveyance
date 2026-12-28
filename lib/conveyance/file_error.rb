# frozen_string_literal: true

module Conveyance
  class FileError < Error
    attr_reader :problems

    def self.about(file, wrong) = at(Path.new(file:), wrong)

    def self.at(spot, wrong) = new([FileProblem.new(spot:, message: "#{wrong}.")])

    def self.gather(items)
      problems = items.flat_map do |item|
        yield item
        [] #: Array[FileProblem]
      rescue FileError => error
        error.problems
      end
      raise new(problems.uniq) if problems.any?
    end

    def initialize(problems)
      @problems = problems
      super(problems.join("\n"))
    end

    def first_from(folder) = problems.fetch(0).line_from(folder)

    def shortfall = Tally.of("problem", problems)
  end
end
