# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Ancestry < Data.define(:folder, :shared_drives)
      def self.of(folder) = new(folder:, shared_drives: Gem.win_platform?)

      def folders = shared_drives ? above.reject(&:root?) : above

      private def above = Pathname(folder).ascend.drop(1)
    end
  end
end
