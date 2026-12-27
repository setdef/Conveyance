# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TablePackage < Data.define(:folder, :references)
      def self.from(facts, folder:)
        facts => { packageLocation: location, packageDependencies: references }
        new(folder: File.expand_path(location, folder), references: references.to_h.compact)
      end

      def used(name, packages)
        reference = references[name]
        # It is a pair when the package has another name in the registry.
        packages[reference.is_a?(Array) ? reference : [name, reference]]
      end

      def folders(packages) = references.keys.to_h { |name| [name, used(name, packages)&.folder] }.compact
    end
  end
end
