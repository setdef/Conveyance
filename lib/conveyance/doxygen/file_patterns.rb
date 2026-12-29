# frozen_string_literal: true

module Conveyance
  class Doxygen
    class FilePatterns
      # A star stands for any text, with slashes and dots in it, and a backslash for itself.
      WILDCARDS = File::FNM_DOTMATCH | File::FNM_NOESCAPE

      private_constant :WILDCARDS

      def initialize(texts, root:, fold:)
        # What is behind a = is a program for the files.
        @patterns = texts.map { |text| text.sub(/=.*/, "") }
        @root = root
        @fold = fold
      end

      def pass?(path) = @patterns.empty? || fit?(path)

      def fit?(path) = @patterns.any? { |pattern| match?(pattern, File.basename(path)) || match?(pattern, "#{base(pattern)}/#{path}") }

      private def base(pattern)
        # A pattern such as */test/* fits every file of a project that is in a folder called
        # test, and says nothing about any of them. So it counts from the project's root on.
        match?(pattern, "#{@root}/") ? "" : @root
      end

      private def match?(pattern, path)
        # Ruby's flag for this leaves out the letters in a set, such as [ch].
        @fold ? File.fnmatch?(pattern.downcase, path.downcase, WILDCARDS) : File.fnmatch?(pattern, path, WILDCARDS)
      end
    end
  end
end
