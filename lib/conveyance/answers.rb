# frozen_string_literal: true

module Conveyance
  class Answers < Data.define(:session, :command, :prompt)
    def settings(root)
      interview = Interview.new(command:, prompt:)
      # One kind at a time, so that a person says how it moves before the next question.
      moving = kinds(root).filter_map { |kind| [kind.label, KindSettings.new(form: interview.form(kind))] if interview.moves?(kind) }
      raise Unready, "wrote no settings file: with nothing to move, there is nothing to write" if moving.empty?

      Settings.new(listed: moving.to_h)
    end

    private def kinds(root)
      labels = command.kinds
      kinds = session.kinds
      labels.empty? ? kinds.all.select { |kind| kind.layout.root?(root.path) } : kinds.chosen(labels)
    end
  end
end
