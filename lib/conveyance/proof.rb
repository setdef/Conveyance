# frozen_string_literal: true

module Conveyance
  class Proof < Data.define(:before, :after)
    def differences = after.merge(before).reject { |name, _entry| same?(name) }

    private def same?(name) = before[name]&.text == after[name]&.text
  end
end
