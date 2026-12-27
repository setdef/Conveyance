# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Pattern
      def initialize(word)
        @word = Regexp.escape(TightCode.of(word).text)
      end

      def name = /(?<!\w)#{@word}(?!\w)/

      def declaration
        # Something of a type has the name, which nothing that uses it says.
        /\A(?!return\b|\#)(?:[\w:<>,*&() ]*[\w>*&) ])(?<!\w)#{@word}[(;\[]/
      end

      def namespace = /\A(?:inline )?namespace (?:\w+::)*#{@word[/\w+\z/]}\{\z/

      def head = /(?<!\w)#{@word}\((?<parameters>(?:[^()]|\((?:[^()]|\([^()]*\))*\))*)\)/
    end
  end
end
