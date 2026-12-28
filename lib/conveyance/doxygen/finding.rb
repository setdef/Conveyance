# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Finding < Data.define(:comment, :home, :destination)
      def lost? = destination.lost?

      def counted? = destination.counted

      def to_comment = comment.named(destination.name, home.headers)

      def problems(declarations) = destination.objections(comment, home, declarations).map { |objection| to_comment.problem(objection) }
    end
  end
end
