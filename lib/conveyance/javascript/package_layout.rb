# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PackageLayout
      def root?(path) = File.file?(File.join(path, PackageTree::MANIFEST))

      def narrow(project) = project

      def read(project) = project.read_tree(PackageTree)

      def to_s = PackageTree::MANIFEST
    end
  end
end
