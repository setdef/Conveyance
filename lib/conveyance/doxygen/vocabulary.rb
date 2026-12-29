# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Vocabulary < Data.define(:aliases, :banner)
      # A row of stars, which starts a doc comment where the project's Doxyfile says so.
      BANNER = %r{\A/\*{3}}

      # The commands that say what a comment is about, and those that open and close a group.
      ELSEWHERE = /#{Command::START}(?:(?:addtogroup|category|class|concept|def|defgroup|dir|enum|example|file|fn|idlexcept|interface|mainpage|module|name|namespace|package|page|property|protocol|struct|subpage|typedef|union|var|weakgroup)(?!\w)|[{}]|overload[ \t]+\S)/

      private_constant :BANNER, :ELSEWHERE

      def documentation?(comment) = CommentStyle.of(comment).doxygen? || (banner && comment.match?(BANNER))

      def elsewhere?(text, subject)
        # Doxygen takes a comment with two of them for two comments.
        [text, *aliases.behind(text)].join("\n").gsub(ELSEWHERE).count > [*subject].size
      end
    end
  end
end
