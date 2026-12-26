# frozen_string_literal: true

module Conveyance
  class Interview < Data.define(:command, :prompt)
    MOVES = {
      "rdoc" => "Move the comments that RDoc documents, from lib/ to sig/? [y/n]",
      "jsdoc" => "Move the JSDoc comments in .js files onto the .d.ts files beside them? [y/n]",
    }.freeze

    FORM = <<~QUESTION.chomp
      RDoc hides what is between #-- and #++ in lib/, and not in sig/. Moved as written, that text is on RDoc's pages. Moved as markdown, it is in a page's source, and ri prints it.
      As markdown, for pages that RDoc builds, or as written, for pages that YARD builds?
    QUESTION

    YES_NO = %w[y yes n no].to_h { [it, it] }.freeze

    private_constant :MOVES, :FORM, :YES_NO

    def moves?(kind) = answer(MOVES.fetch(kind.label), YES_NO).start_with?("y")

    def form(kind)
      forms = kind.forms
      answer(FORM, forms.to_h { [it, it] }) if forms.any?
    end

    private def answer(question, answers) = prompt.ask(question, answers) || raise(Unready, Unanswered.new(command:).to_s)
  end
end
