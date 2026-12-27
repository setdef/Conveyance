# frozen_string_literal: true

module Conveyance
  class GivenForms < Data.define(:kinds, :values)
    def by_kind = values.to_h { |form| [kinds.fetch(0), form] }
  end
end
