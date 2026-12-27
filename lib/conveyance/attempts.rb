# frozen_string_literal: true

module Conveyance
  class Attempts
    attr_reader :results

    def initialize(items)
      failures = [] #: Array[FileError]
      @results = items.filter_map do |item|
        yield item
      rescue FileError => error
        failures << error
        nil
      end
      @failures = failures
    end

    def problems = @failures.flat_map(&:problems).uniq
  end
end
