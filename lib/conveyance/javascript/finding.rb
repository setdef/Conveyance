# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Finding < Data.define(:name, :comment, :addresses)
      def +(other) = with(addresses: addresses | other.addresses)

      def span = comment.span

      def to_comment = (comment.bound_for(addresses) if addresses.any?)

      def problems(scope) = (comment.traits.objections(scope) + addresses.flat_map(&:objections)).map { |objection| comment.problem(name, objection) }
    end
  end
end
