# frozen_string_literal: true

module Conveyance
  class StrayForm < Data.define(:command, :words)
    def to_s
      return "jsdoc comments always move as they are written, so leave out --as" if words.kinds.any?

      "--as needs a kind of comment: conveyance #{command} rdoc --as=#{words.form}"
    end
  end
end
