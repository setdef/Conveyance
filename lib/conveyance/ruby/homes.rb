# frozen_string_literal: true

module Conveyance
  class Ruby
    class Homes < Data.define(:left_out, :declared)
      LEFT_OUT = ", which RDoc leaves out of the documentation. Change that in .rdoc_options or a .document file"

      private_constant :LEFT_OUT

      def problems(comment) = lost(comment).map { |name| Problem.about(name, comment.place, ["would go to ", Path.new(file: (comment.homes & left_out).fetch(0)), LEFT_OUT]) }

      def take(comment)
        names = comment.names - lost(comment)
        comment.with(names:) if names.any?
      end

      private def lost(comment) = left_out.intersect?(comment.homes) ? comment.names.reject { |name| declared.has?(name) } : []
    end
  end
end
