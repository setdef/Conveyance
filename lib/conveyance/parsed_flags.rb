# frozen_string_literal: true

module Conveyance
  class ParsedFlags
    def initialize(output)
      @output = output
    end

    def read
      # Usage's grammar drops a value given to a flag that doesn't take one.
      dropping = @output.tokens.find { |token| token.word.include?("=") && token.roles.none?(Ferro::UsageLib::Parse::TokenRole::Value) }
      return Mistake.valued(dropping.word) if dropping

      @output.flags.to_h { |flag, value| [flag.name, value.to_s] }
    end
  end
end
