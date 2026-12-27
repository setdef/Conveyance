# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PackageTree < Tree
      MANIFEST = "package.json"

      INSTALLED = "node_modules"

      private_constant :INSTALLED

      private def read_file_into(texts)
        home = PairName.new(file:).home
        return if home == file || !File.exist?(File.join(root, home)) || texts.leaves?(home)
        # What a link in the project leads to is read where it is.
        return confined("a file") if File.symlink?(full)

        FileError.gather([file, home]) { |path| ProjectFile.new(root:, file: path).read_into(texts) }
      end

      # A folder with a manifest is a project by itself.
      private def names = super.reject { |name| name == INSTALLED || File.exist?(File.join(full, name, MANIFEST)) }
    end
  end
end
