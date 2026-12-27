# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Objections < Data.define(:traits)
      NOTICE = "has a license or copyright notice in its comment. Put the notice in another comment, with a blank line below it"

      DIRECTIVE = "has a directive for a tool in its comment. Put the directive in another comment, which starts with // or /*"

      SNIPPET = "is in an SPDX snippet, and its comment would leave the license there. Move the comment by hand, with the snippet's notice"

      private_constant :NOTICE, :DIRECTIVE, :SNIPPET

      def to_a = answers.select { |_objection, applies| applies }.keys.map { |objection| [objection] }

      private def answers
        words = traits.words
        { NOTICE => words.notice?, DIRECTIVE => words.directive?, SNIPPET => traits.snippet }
      end
    end
  end
end
