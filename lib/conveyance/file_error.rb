# frozen_string_literal: true

module Conveyance
  class FileError < Error
    attr_reader :problems

    def self.about(file, wrong) = new([FileProblem.new(path: Path.new(file:), message: "#{wrong}, then run conveyance again.")])

    def initialize(problems)
      @problems = problems
      super(problems.join("\n"))
    end
  end
end
