# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Finding < Data.define(:name, :comment, :addresses)
      def comments = addresses.map { |address| comment.on(address.name) }

      def explained = addresses.grep(Overload).map { |address| comment.on(address.name) }

      def problems(scope) = (comment.traits.objections(scope) + addresses.flat_map(&:objections)).map { |objection| comment.on(name).problem(objection) }
    end
  end
end
