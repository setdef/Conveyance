# frozen_string_literal: true

module Conveyance
  class GivenForms < Data.define(:kinds, :values)
    def by_kind
      values.to_h do |value|
        kind, _sign, form = value.rpartition("=")
        [kind.empty? ? kinds.fetch(0) : kind, form]
      end
    end

    def bare = values.grep_v(/=/).last
  end
end
