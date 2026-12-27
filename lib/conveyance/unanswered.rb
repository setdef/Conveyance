# frozen_string_literal: true

module Conveyance
  class Unanswered < Data.define(:command)
    def to_s
      given = command.kinds
      moving = given.empty? ? ["rdoc"] : given
      "wrote no settings file. Say what moves and how: #{about(moving).init}, for pages that RDoc builds, or with #{about(moving, form: 'written').manner.join}, for pages that YARD builds#{others if given.empty?}"
    end

    private def others = ". For JSDoc comments: #{about(['jsdoc']).init}. For Doxygen comments: #{about(['doxygen']).init}. For several, such as RDoc and JSDoc: #{about(%w[rdoc jsdoc]).init}"

    private def about(kinds, form: "markdown") = command.with(kinds:, forms: { "rdoc" => form }.slice(*kinds))
  end
end
