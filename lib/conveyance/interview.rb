# frozen_string_literal: true

module Conveyance
  class Interview < Data.define(:command, :prompt)
    MOVES = {
      "rdoc" => "Move the comments that RDoc documents, from lib/ to sig/? [y/n]",
      "jsdoc" => "Move the JSDoc comments in .js files onto the .d.ts files beside them? [y/n]",
    }.transform_values { |text| Question.new(text:, answers: { "y" => "yes", "yes" => "yes", "n" => "no", "no" => "no" }) }.freeze

    FORM = <<~QUESTION.chomp
      RDoc hides what is between #-- and #++ in lib/, and not in sig/. Moved as written, that text is on RDoc's pages. Moved as markdown, it is in a page's source, and ri prints it.
      As markdown, for pages that RDoc builds, or as written, for pages that YARD builds?
    QUESTION

    private_constant :MOVES, :FORM

    def moves?(kind) = command.kinds.any? || answer(MOVES.fetch(kind.label)) == "yes"

    def form(kind) = command.forms[kind.label] || asked(kind.forms)

    private def asked(forms) = (answer(Question.new(text: FORM, answers: forms.to_h { [it, it] })) if forms.any?)

    private def answer(question) = prompt.ask(question) || raise(Unready, Unanswered.new(command:).to_s)
  end
end
