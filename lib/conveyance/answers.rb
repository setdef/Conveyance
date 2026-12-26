# frozen_string_literal: true

module Conveyance
  class Answers < Data.define(:session, :command)
    def settings
      form = command.form
      raise Unready, Unanswered.new(command:).to_s unless form || formless?

      Settings.new(forms: { session.kinds.only(command.kinds).label => form })
    end

    private def formless? = command.kinds.any? { |label| session.kinds.named(label).forms.empty? }
  end
end
