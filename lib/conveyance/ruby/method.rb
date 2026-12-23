# frozen_string_literal: true

module Conveyance
  class Ruby
    class Method < Member
      def name = "#{scope}#{@object.singleton ? '.' : '#'}#{@object.name}"
    end
  end
end
