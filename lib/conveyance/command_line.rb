# frozen_string_literal: true

module Conveyance
  class CommandLine
    GRAMMAR = Grammar.new(File.expand_path("../../conveyance.usage.kdl", __dir__))

    private_constant :GRAMMAR

    def initialize(words)
      @words = words
    end

    def request
      # Help wins over every mistake, so each word is first asked for it alone.
      return Help.new(page: GRAMMAR.help_page) if @words.any? { |word| GRAMMAR.asks_for_help?(word) }

      flags = GRAMMAR.flags(@words)
      return flags if flags.is_a?(Mistake)

      flags.key?("version") ? VersionReport.new : Run.from(flags)
    end
  end
end
