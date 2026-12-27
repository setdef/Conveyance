# frozen_string_literal: true

module Conveyance
  class Ruby
    class SourceFolder < Data.define(:path)
      def self.all(given, otherwise:)
        paths = given.empty? ? [otherwise] : given
        paths.map { |path| at(path) }.uniq
      end

      def self.words(given, word) = given.to_h { |path| [at(path).path, word] }

      def self.at(path)
        # Pathname makes `.` of an empty string.
        cleaned = path.empty? ? path : Pathname(path).cleanpath.to_s
        ((cleaned == ".") ? RootFolder : self).new(path: cleaned)
      end

      def pattern(below) = "#{GivenFolder.literally(path)}/#{below}"

      def lists = [*above.map { |folder| folder.pattern(".document") }, pattern("**/.document")]

      def relative(file)
        below = file.delete_prefix("#{path}/")
        below unless below == file
      end

      def join(file) = "#{path}/#{file}"

      private def above = Pathname(path).dirname.descend.map { |folder| SourceFolder.at(folder.to_s) }
    end
  end
end
