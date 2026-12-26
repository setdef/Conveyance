# frozen_string_literal: true

module Conveyance
  class Unanswered < Data.define(:command)
    def to_s = "wrote no settings file. Say what moves and how: #{example('rdoc', 'markdown')}, for pages that RDoc builds, or with --as=written, for pages that YARD builds#{others}"

    private def others
      ". For JSDoc comments: #{example('jsdoc', nil)}" if command.kinds.empty?
    end

    private def example(kind, form) = command.with(kinds: [kind], form:).init
  end
end
