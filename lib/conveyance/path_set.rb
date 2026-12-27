# frozen_string_literal: true

module Conveyance
  class PathSet
    def initialize(identities)
      @identities = identities.to_set
    end

    def cover?(path) = path.ascend.any? { |step| @identities.include?(FileIdentity.of(step)) }
  end
end
