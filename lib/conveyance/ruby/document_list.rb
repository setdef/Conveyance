# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocumentList < Data.define(:folder, :text)
      GLOB = File::FNM_PATHNAME | File::FNM_EXTGLOB

      # Matches the end of a folder's path as well. After a pattern that ends in a
      # slash it adds nothing, so that matches only folders.
      FOLDER_TOO = "{,/}"

      private_constant :GLOB, :FOLDER_TOO

      def select(paths) = paths.select { |path| patterns.any? { |pattern| File.fnmatch?(pattern + FOLDER_TOO, path, GLOB) } }

      private def patterns = text.lines.flat_map { |line| line.partition("#").first.split }.map { |pattern| Pathname(folder).cleanpath.join(pattern).to_s }
    end
  end
end
