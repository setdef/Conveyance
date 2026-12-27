# frozen_string_literal: true

module Conveyance
  class Unanswered < Data.define(:command)
    def to_s = "wrote no settings file. Say what moves and how: #{example('rdoc', { 'rdoc' => 'markdown' })}, for pages that RDoc builds, or with --as=written, for pages that YARD builds#{others}"

    private def others
      ". For JSDoc comments: #{example('jsdoc', {})}" if command.kinds.empty?
    end

    private def example(kind, forms) = command.with(kinds: [kind], forms:).init
  end
end
