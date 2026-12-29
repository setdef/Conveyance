# frozen_string_literal: true

module Conveyance
  class Doxygen
    module Command
      START = /(?<![\\@])(?:[\\@]{2})*[\\@]/
    end
  end
end
