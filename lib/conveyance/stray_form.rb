# frozen_string_literal: true

module Conveyance
  class StrayForm < Data.define(:command, :forms)
    def to_s
      given = forms.values.last
      given ? reason(given.delete_prefix("rdoc=")) : ""
    end

    private def reason(form)
      kinds = forms.kinds
      return "--as needs a kind of comment: conveyance #{command} rdoc --as=#{form}" if kinds.empty?
      return "#{kinds.join(' and ')} comments always move as they are written, so leave out --as" unless kinds.include?("rdoc")

      bare = forms.bare
      (bare && kinds.size > 1) ? "with more than one kind, --as takes the kind too: --as rdoc=#{bare}" : ""
    end
  end
end
