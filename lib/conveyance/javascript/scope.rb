# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Scope < Data.define(:file, :names)
      def objections(links) = (links - names).uniq.map { |name| ["links to #{name}, which ", Path.new(file:), " doesn't have. Declare or import it there"] }
    end
  end
end
