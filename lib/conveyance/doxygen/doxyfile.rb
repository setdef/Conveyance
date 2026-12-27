# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Doxyfile
      NAME = %r{(?:\A|/)(?:(?:[^/]+\.)?doxyfile(?:[._-][^/]+)?|doxy(?:gen)?\.(?:cfg|conf|config)(?:\.in)?)\z}i

      def self.in(sources)
        # A project can have several, for different pages. The one nearest to the root is
        # the one for all of it.
        file = sources.map(&:first).grep(NAME).min_by { |path| [path.count("/"), path] }
        new(file ? sources[file].gsub("\r\n", "\n") : "")
      end

      def initialize(text)
        @settings = Setting.all(text).group_by(&:name)
      end

      def [](name) = @settings.fetch(name, []).reduce([]) { |values, setting| setting.after(values) }

      def on?(name) = self[name].last.to_s.casecmp?("yes")
    end
  end
end
