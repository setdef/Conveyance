# frozen_string_literal: true

module Conveyance
  class Interview < Data.define(:command, :prompt)
    CONSENT = %w[y yes n no].to_h { [it, it] }.freeze

    FORM = <<~QUESTION.chomp
      RDoc hides what is between #-- and #++ in lib/, and not in sig/. Moved as written, that text is on RDoc's pages. Moved as markdown, it is in a page's source, and ri prints it.
      As markdown, for pages that RDoc builds, or as written, for pages that YARD builds?
    QUESTION

    private_constant :CONSENT, :FORM

    def moves?(kind) = command.kinds.any? || answer(Question.new(text: "#{kind.question} [y/n]", answers: CONSENT)).start_with?("y")

    def form(kind) = command.forms[kind.label] || asked(kind.forms)

    private def asked(forms) = (answer(Question.new(text: FORM, answers: forms.to_h { [it, it] })) if forms.any?)

    private def answer(question) = prompt.ask(question) || raise(Unready, Unanswered.new(command:).to_s)
  end
end
