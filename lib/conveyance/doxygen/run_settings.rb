# frozen_string_literal: true

module Conveyance
  class Doxygen
    class RunSettings < Data.define(:doxyfile, :start)
      # What has a word that a build or a shell fills in, and what programs read in different
      # ways: a backslash, and a ! at the start of a set.
      OPEN = /[$@%{}\\]|\[!/

      private_constant :OPEN

      def lead = (paths("INPUT") + paths("EXCLUDE")).count { |path| start.lead?(path) }

      def switch(name) = Switch.new(words: known(name))

      def patterns(name, fold:) = FilePatterns.new(known(name), root: start.root, fold:)

      def paths(name) = known(name).filter_map { |given| start.path(given) }

      private def known(name) = doxyfile.paths(name).grep_v(OPEN)
    end
  end
end
