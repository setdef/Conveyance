# frozen_string_literal: true

module Conveyance
  class NoSettings
    def kinds = []

    def form(_kind, move) = move.form
  end
end
