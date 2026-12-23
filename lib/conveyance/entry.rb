# frozen_string_literal: true

module Conveyance
  class Entry < Data.define(:place, :text)
    def +(other) = with(text: "#{text}\n#{other.text}".strip)
  end
end
