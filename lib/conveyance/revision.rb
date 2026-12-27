# frozen_string_literal: true

module Conveyance
  class Revision < Data.define(:file, :before, :after)
  end
end
