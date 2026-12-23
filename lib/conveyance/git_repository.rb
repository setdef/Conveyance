# frozen_string_literal: true

module Conveyance
  module GitRepository
    def self.folders_above(folder)
      ascended = Pathname(folder).ascend.map(&:to_s)
      top = ascended.index { |ancestor| File.exist?(File.join(ancestor, ".git")) }
      ascended.take(top.to_i + 1).drop(1)
    end
  end
end
