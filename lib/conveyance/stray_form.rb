# frozen_string_literal: true

module Conveyance
  class StrayForm < Data.define(:command, :forms)
    def to_s
      kinds = forms.kinds
      return "" if forms.values.empty? || kinds.include?("rdoc")
      return "jsdoc comments always move as they are written, so leave out --as" if kinds.any?

      "--as needs a kind of comment: conveyance #{command} rdoc --as=#{forms.values.last}"
    end
  end
end
