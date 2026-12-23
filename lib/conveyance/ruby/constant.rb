# frozen_string_literal: true

module Conveyance
  class Ruby
    class Constant < Member
      # RDoc documents a constant outside every class as one of Object's.
      def name = "#{scope}::#{@object.name}".delete_prefix("Object::")
    end
  end
end
