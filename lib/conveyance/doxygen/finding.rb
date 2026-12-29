# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Finding < Data.define(:comment, :home, :destination)
      def to_comment = comment.bound_for(destination, home.headers)

      def problems(declarations) = destination.objections(comment, home, declarations).map { |objection| to_comment.problem(objection) }
    end
  end
end
