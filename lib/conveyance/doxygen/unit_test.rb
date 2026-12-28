# frozen_string_literal: true

module Conveyance
  class Doxygen
    class UnitTest < Data.define(:code, :unity)
      # GoogleTest, Catch2, doctest, Boost.Test, Check, CppUTest, and Unity's fixtures have one
      # of the two words in the name of each macro that starts a test or a suite. What is behind
      # the parentheses tells one from a macro in front of a function, such as TEST_API(int).
      MACRO = /\A(?:(?:[A-Z\d]+_)*(?:TEST|SCENARIO)(?:_[A-Z\d]+)*(?<list>\((?:[^()]++|\g<list>)*\)))+[{;]\z/

      # What Unity's generate_test_runner.rb takes for a test.
      FUNCTION = /\Avoid (?:test|spec|should)\w*\(/

      UNITY = %r{^[ \t]*\#[ \t]*include[ \t]*["<](?:[^">\n]*/)?unity\.h[">]}

      private_constant :MACRO, :FUNCTION, :UNITY

      def self.unity?(text) = text.match?(UNITY)

      def macro? = code.match?(MACRO)

      def function? = unity && code.match?(FUNCTION)
    end
  end
end
