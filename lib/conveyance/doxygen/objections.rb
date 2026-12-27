# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Objections < Data.define(:comment)
      NOTICE = "has a license or copyright notice in its comment. Put the notice in another comment, with a blank line below it"

      DIRECTIVE = "has a directive for a tool in its comment. Put the directive in another comment, which starts with // or /*"

      SNIPPET = "is in an SPDX snippet, and its comment would leave the license there. Move the comment by hand, with the snippet's notice"

      private_constant :NOTICE, :DIRECTIVE, :SNIPPET

      def to_a
        words = comment.words
        { NOTICE => words.notice?, DIRECTIVE => words.directive?, SNIPPET => comment.circumstances.snippet }.select { |_objection, applies| applies }.keys.map { |objection| [objection] }
      end
    end
  end
end
