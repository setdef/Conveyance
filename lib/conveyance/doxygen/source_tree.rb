# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SourceTree < Tree
      # What a folder has that a build wrote, or that is a repository by itself.
      APART = %w[CMakeCache.txt build.ninja meson-private .git].freeze

      FILE = Regexp.union(SourcePath::CODE, DoxyfileName::PATTERN)

      private_constant :APART, :FILE

      private def pass_over_into(texts) = LeftHeaders.new(root:, file:).offer_to(texts)

      private def read_file_into(texts)
        take_into(texts) if file.match?(FILE)
      end

      private def take_into(texts) = ProjectFile.new(root:, file:).read_into(texts)

      private def signs = APART
    end
  end
end
