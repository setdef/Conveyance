# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SourceTree < Tree
      # What a folder has that a build wrote, or that is a repository by itself.
      APART = %w[CMakeCache.txt build.ninja meson-private .git].freeze

      FILE = Regexp.union(SourcePath::CODE, Doxyfile::NAME)

      private_constant :APART, :FILE

      protected def read_entry_into(texts)
        super
        LeftHeaders.new(root:, file:).offer_to(texts) if texts.leaves?(file)
      end

      private def read_file_into(texts)
        ProjectFile.new(root:, file:).read_into(texts) if file.match?(FILE)
      end

      private def names = super.reject { |name| APART.any? { |sign| File.exist?(File.join(full, name, sign)) } }
    end
  end
end
