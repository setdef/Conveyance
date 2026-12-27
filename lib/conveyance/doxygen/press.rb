# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Press
      def initialize(installation, scratch)
        @installation = installation
        @scratch = scratch
      end

      def compounds(texts, settings)
        return {} if texts.empty?

        @scratch.open do |workplace|
          workplace.write(texts, settings)
          @installation.work_in(workplace)
          workplace.output.compounds
        end
      end
    end
  end
end
