# frozen_string_literal: true

module Conveyance
  class Ruby
    class Homes < Data.define(:left_out, :declarations)
      LEFT_OUT = ", which RDoc leaves out of the documentation. Change that in .rdoc_options or a .document file"

      private_constant :LEFT_OUT

      def lost(comments) = comments.select { |comment| left_out.intersect?(comment.homes) && declarations.none? { |declaration| declaration.names.include?(comment.name) } }

      def problem(comment) = comment.problem(["would go to ", Path.new(file: (comment.homes & left_out).fetch(0)), LEFT_OUT])
    end
  end
end
