# frozen_string_literal: true

module Conveyance
  class GivenPath < Data.define(:given, :from)
    def followed
      # The system follows a link before the `..` after it, where
      # `File.expand_path` drops both, and reads `~` as a name.
      File.realpath(given, from)
    rescue SystemCallError
      File.absolute_path?(given) ? given : File.join(from, given)
    end
  end
end
