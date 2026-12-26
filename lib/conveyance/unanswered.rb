# frozen_string_literal: true

module Conveyance
  class Unanswered < Data.define(:command, :kind)
    def to_s
      example = command.with(kinds: [kind], form: "markdown").init
      "wrote no settings file. Say what moves and how: #{example}, for pages that RDoc builds, or with --as=written, for pages that YARD builds"
    end
  end
end
