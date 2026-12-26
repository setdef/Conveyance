# frozen_string_literal: true

module Conveyance
  class Answers < Data.define(:session, :command)
    def settings
      kind = session.kind_among(command.kinds).label
      form = command.form || raise(Unready, Unanswered.new(command:, kind:).to_s)
      Settings.new(forms: { kind => form })
    end
  end
end
