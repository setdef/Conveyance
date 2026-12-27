# frozen_string_literal: true

module Conveyance
  class NoSettings
    def kinds = []

    def left = []

    def of(_kind) = KindSettings.new
  end
end
