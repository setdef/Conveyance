# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsWritten
      def carry(parts, _comment) = RbsComment.of(parts.moving)
    end
  end
end
