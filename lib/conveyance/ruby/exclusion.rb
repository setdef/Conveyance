# frozen_string_literal: true

module Conveyance
  class Ruby
    class Exclusion < Data.define(:pattern)
      # A folder that RDoc passes over, since tests are in it.
      TESTS = %r{(?:\A|/)(?:#{::RDoc::RDoc::TEST_SUITE_DIRECTORY_NAMES.join('|')})/\z}

      private_constant :TESTS

      def cover?(path)
        # RDoc compares the pattern with a path from the root of the disk when it is
        # run without arguments, and with one from the project's root otherwise.
        path.match?(TESTS) || "/#{path}".chomp("/").then { |name| [name, name.delete_prefix("/")].any?(pattern) }
      end
    end
  end
end
