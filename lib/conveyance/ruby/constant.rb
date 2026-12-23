# frozen_string_literal: true

module Conveyance
  class Ruby
    class Constant < Member
      def name
        # RDoc documents a constant outside every class as one of Object's.
        "#{scope}::#{@object.name}".delete_prefix("Object::")
      end
    end
  end
end
