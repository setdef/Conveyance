# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Surroundings < Data.define(:root, :above, :owners)
      def self.of(root) = new(root:, above: Ancestry.of(root).folders, owners: Owners.trusted_with(root))

      def all(*names)
        paths = [root, *above].product(names).map { |folder, name| File.join(folder, name) }
        paths.select { |path| File.exist?(path) && trusted?(path) }
      end

      private def trusted?(path) = path.start_with?(File.join(root, "")) || owners.own?(path)
    end
  end
end
