# frozen_string_literal: true

module Conveyance
  class PathSet
    def initialize(identities)
      @identities = identities.to_set
    end

    def cover?(path) = path.ascend.any? { |step| step.exist? && @identities.include?(FileIdentity.of(step)) }

    def reach?(path)
      cover?(path) || cover?(path.realpath)
    rescue SystemCallError
      false
    end
  end
end
