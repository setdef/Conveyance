# frozen_string_literal: true

module Conveyance
  class Layout < Data.define(:folders, :patterns)
    def to_s = folders.map { |folder| "#{folder}/" }.join(" and ")
  end
end
