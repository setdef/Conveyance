# frozen_string_literal: true

module Conveyance
  class Ruby
    class Snippet < Data.define(:notice)
      # Markdown that RDoc doesn't print. The usual comment can't stand between a
      # comment and its declaration, since RBS would read it as documentation.
      STOP = "\n\n [SPDX-SnippetEnd]: #"

      private_constant :STOP

      def cover(comment) = notice.empty? ? comment : comment.with(text: comment.text + STOP)

      NONE = new(notice: "")
    end
  end
end
