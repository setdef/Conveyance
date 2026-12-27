# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PackageTable < Data.define(:packages)
      def self.from(json, folder:)
        kept = JSON.parse(json, symbolize_names: true).fetch(:packageRegistryData).flat_map { |name, versions| [name].product(versions) }
        new(packages: kept.to_h { |name, (reference, facts)| [[name, reference], TablePackage.from(facts, folder:)] })
      end

      def typescript_of(project) = libraries.select { |library| library.for?(project) }.max_by(&:nearness)&.installation

      private def libraries = packages.values.filter_map { |user| TabledLibrary.of(user, packages) }
    end
  end
end
