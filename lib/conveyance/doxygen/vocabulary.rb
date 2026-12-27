# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Vocabulary < Data.define(:aliases, :banner)
      # A row of stars, which starts a doc comment where the project's Doxyfile says so.
      BANNER = %r{\A/\*{3,}[^*/]}

      # The commands that say what a comment is about, whatever is below it, and those that
      # open and close a group.
      ELSEWHERE = /(?<![\\@])[\\@](?:(?:addtogroup|category|class|concept|def|defgroup|dir|enum|example|file|fn|idlexcept|interface|mainpage|module|name|namespace|package|page|property|protocol|struct|subpage|typedef|union|var|weakgroup)(?!\w)|[{}]|overload[ \t]+\S)/

      COMMAND = /(?<![\\@])[\\@]([\w-]+)/

      private_constant :BANNER, :ELSEWHERE, :COMMAND

      def initialize(aliases:, banner: false) = super

      def documentation?(comment) = CommentStyle.of(comment).doxygen? || (banner && comment.match?(BANNER))

      def elsewhere?(text)
        # An alias can stand for text with another one in it.
        text.match?(ELSEWHERE) || text.scan(COMMAND).flatten.any? { |name| alias_elsewhere?(name) }
      end

      private def alias_elsewhere?(name) = aliases.key?(name) && with(aliases: aliases.except(name)).elsewhere?(aliases.fetch(name))
    end
  end
end
