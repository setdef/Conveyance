# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Objections < Data.define(:comment, :scope)
      CHECKED = "has types in its comment, or tags that TypeScript's check of the file uses, and Conveyance can't tell yet whether the check needs them. Take them out if the declaration has the types, or move the comment by hand"

      NOTICE = "has a license or copyright notice in its comment. Put the notice in another comment, with a blank line below it"

      DIRECTIVE = "has a directive for a tool in its comment. Put the directive in another comment, which starts with // or /*"

      SNIPPET = "is in an SPDX snippet, and its comment would leave the license there. Move the comment by hand, with the snippet's notice"

      private_constant :CHECKED, :NOTICE, :DIRECTIVE, :SNIPPET

      def to_a = answers.select { |_objection, applies| applies }.keys.map { |objection| [objection] } + scope.objections(comment.links)

      private def answers
        words = comment.words
        { CHECKED => comment.checked, NOTICE => words.notice?, DIRECTIVE => words.directive?, SNIPPET => comment.snippet }
      end
    end
  end
end
