# frozen_string_literal: true

module Conveyance
  class Doxygen
    class RunFolder < Data.define(:root, :folder)
      def path(given)
        # File.absolute_path would give a name the capitals that it has on a Windows disk, and
        # Doxygen compares the names as they are written.
        full = "#{Pathname(root).join(folder, given).cleanpath}/"
        top = "#{root}/"
        return Steps::ROOT if top.start_with?(full)

        full.delete_prefix(top).chomp("/") if full.start_with?(top)
      end

      def lead?(path) = File.exist?(File.join(root, path))
    end
  end
end
