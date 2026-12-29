# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Doxyfile
      # A line that goes on below. One with a comment alone never does.
      UNFINISHED = /^(?![ \t]*\#)(.*)\\[ \t]*\n/

      # The start of a line that stands for others: those of another file, or what a build or a
      # shell fills in.
      ELSEWHERE = /\n[ \t]*(?:@(?!INCLUDE_PATH\b)|\$)/

      # A value that nobody knows, as such a word is one.
      UNKNOWN = "@"

      private_constant :UNFINISHED, :ELSEWHERE, :UNKNOWN

      def self.in(texts) = new(texts.fetch(DoxyfileName.nearest(texts.keys), ""))

      def initialize(text)
        @text = "\n#{text.gsub(UNFINISHED, '\1 ')}"
        @settings = Setting.all(@text).group_by(&:name)
      end

      def [](name) = values(name).map(&:to_s)

      def paths(name)
        # Whatever is below the last line that gives the setting could give it again.
        below = @text.rpartition(/^[ \t]*#{name}[ \t]*=/).last
        below.match?(ELSEWHERE) ? [UNKNOWN] : values(name).map(&:to_path)
      end

      def on?(name) = Switch.new(words: self[name]).on?

      private def values(name) = @settings.fetch(name, []).reduce([]) { |values, setting| setting.after(values) }
    end
  end
end
