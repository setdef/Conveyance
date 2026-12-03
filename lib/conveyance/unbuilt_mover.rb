# frozen_string_literal: true

module Conveyance
  class UnbuiltMover
    def initialize(err:)
      @err = err
    end

    def call(_project, _options)
      @err.puts "conveyance: moving doc comments is not built yet"
      2
    end
  end
end
