# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocumentList < Data.define(:folder, :text)
      GLOB = File::FNM_PATHNAME | File::FNM_EXTGLOB

      private_constant :GLOB

      def select(paths) = paths.select { |path| patterns.any? { |pattern| match?(pattern, path) } }

      private def patterns = text.lines.flat_map { |line| line.partition("#").first.split }.map { |pattern| Pathname(folder).cleanpath.join(pattern).to_s }

      # A pattern that ends in a slash is for folders alone.
      private def match?(pattern, path) = File.fnmatch?(pattern, path, GLOB) || File.fnmatch?(pattern, path.chomp("/"), GLOB)
    end
  end
end
