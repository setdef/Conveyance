# frozen_string_literal: true

module Conveyance
  class NoSettings
    def kinds = raise(Unready, "this project hasn't said what to move. Write it in #{Settings::FILE}, such as #{Settings::EXAMPLE}, or give it after the command: rdoc --as=markdown")

    def form(kind, move)
      move.form || raise(Unready, "say how #{kind.label} comments move: --as=markdown, for pages that RDoc builds, or --as=written, for pages that YARD builds")
    end
  end
end
