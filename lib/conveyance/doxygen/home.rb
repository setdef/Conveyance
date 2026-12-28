# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Home < Data.define(:headers)
      def nearest(found)
        at_home = found.select { |one| headers.include?(yield one) }
        at_home.empty? ? found : at_home
      end
    end
  end
end
