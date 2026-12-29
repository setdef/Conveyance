# frozen_string_literal: true

module Conveyance
  class Doxygen
    module DoxyfileName
      PATTERN = %r{(?:\A|/)(?:(?:[^/]+\.)?doxyfile(?:[._-][^/]+)?|doxy(?:gen)?\.(?:cfg|conf|config)(?:\.in)?)\z}i

      def self.nearest(paths)
        # A project can have several, for different pages. The one nearest to the root is the one
        # for all of it.
        paths.grep(PATTERN).min_by { |path| [path.count("/"), path] }
      end
    end
  end
end
