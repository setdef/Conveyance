# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Surroundings < Data.define(:root, :owners, :shared_drives)
      def self.of(root) = new(root:, owners: Owners.trusted_with(root), shared_drives: Gem.win_platform?)

      def all(name) = [File.join(root, name), *above(name).select { |path| File.exist?(path) && owners.own?(path) }]

      private def above(name) = folders.map { |folder| folder.join(name).to_s }

      private def folders = Pathname(root).ascend.drop(1).reject { |folder| shared_drives && folder.root? }
    end
  end
end
