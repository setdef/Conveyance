# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Doxyfile
      def self.in(sources)
        texts = sources.to_h
        new(texts[DoxyfileName.nearest(texts.keys)].to_s)
      end

      def initialize(text)
        @settings = Setting.all(text).group_by(&:name)
      end

      def [](name) = @settings.fetch(name, []).reduce([]) { |values, setting| setting.after(values) }

      def on?(name) = self[name].join.casecmp?("yes")
    end
  end
end
