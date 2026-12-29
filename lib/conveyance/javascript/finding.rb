# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Finding < Data.define(:name, :comment, :addresses)
      def comments = addresses.map { |address| comment.on([address.name], explained: address.explained) }

      def problems(scope) = (comment.traits.objections(scope) + addresses.flat_map(&:objections)).map { |objection| comment.problem(name, objection) }
    end
  end
end
