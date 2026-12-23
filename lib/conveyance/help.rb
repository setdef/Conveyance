# frozen_string_literal: true

module Conveyance
  class Help < Data.define(:page)
    def answer(session)
      session.console.page(page)
      ExitStatus::DONE
    end
  end
end
