# frozen_string_literal: true

module Conveyance
  class FileError < Error
    attr_reader :problems

    def self.about(file, wrong) = new([FileProblem.new(path: Path.new(file:), message: "#{wrong}, then run conveyance again.")])

    def self.gather(items)
      problems = [] #: Array[FileProblem]
      items.each do |item|
        yield item
      rescue FileError => error
        problems.concat(error.problems)
      end
      raise new(problems) if problems.any?
    end

    def initialize(problems)
      @problems = problems
      super(problems.join("\n"))
    end
  end
end
