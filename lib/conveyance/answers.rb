# frozen_string_literal: true

module Conveyance
  class Answers < Data.define(:session, :command, :prompt)
    def settings(root)
      interview = Interview.new(command:, prompt:)
      kind = named || asked(interview, root)
      Settings.new(listed: { kind.label => KindSettings.new(form: command.forms[kind.label] || interview.form(kind)) })
    end

    private def named
      labels = command.kinds
      session.kinds.only(labels) if labels.any?
    end

    private def asked(interview, root)
      # One kind at most: with two in the settings, a move that names none stops.
      session.kinds.all.find { |kind| kind.layout.root?(root.path) && interview.moves?(kind) } ||
        raise(Unready, "wrote no settings file: with nothing to move, there is nothing to write")
    end
  end
end
