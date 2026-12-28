# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Files
      attr_reader :headers, :catalog, :comments

      def initialize(texts, vocabulary)
        paths = texts.keys
        @headers = paths.grep(SourcePath::HEADER)
        @catalog = Catalog.new(paths)
        @files = texts.each_with_index.to_h { |(path, text), number| [path, CodeFile.new(path, text, number, vocabulary)] }
        FileError.gather(paths) { |path| @files.fetch(path).confirm }
        @comments = @files.values.flat_map(&:comments)
      end

      def copies = @catalog.names(@files.transform_values(&:copy))

      def statements(path) = @files.fetch(path).statements

      def below(comment) = @files.fetch(comment.file).below(comment)
    end
  end
end
