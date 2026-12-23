# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocumentList < Data.define(:folder, :text)
      GLOB = File::FNM_PATHNAME | File::FNM_EXTGLOB

      # Two stars go into folders only in front of a slash.
      ONE_STAR = %r{\*\*(?!/)}

      private_constant :GLOB, :ONE_STAR

      def select(paths)
        globs = text.lines.flat_map { |line| line.partition("#").first.split }.flat_map { |pattern| globs_for(pattern) }
        paths.select { |path| globs.any? { |glob| File.fnmatch?(glob, path, GLOB) } }
      end

      private def globs_for(pattern)
        # A pattern is about the list's folder even when it starts with a slash.
        path = Pathname("./#{folder}#{pattern}").cleanpath.to_s
        return ["#{path}/"] if pattern.end_with?("/")

        path = path.gsub(ONE_STAR, "*")
        [path, "#{path}/"]
      end
    end
  end
end
