# frozen_string_literal: true

module Conveyance
  class HelpSearch
    HELP = "help"

    private_constant :HELP

    def initialize(words, grammar)
      # A mistake in one word can't hide another, since each is read alone.
      readings = words.map { |word| grammar.alone(word) }
      @flags = readings.compact.flat_map { |reading| reading.flags.keys.map(&:name) }
      # The word after -C is a folder, whatever its name is.
      @commands = words.zip([nil, *readings]).filter_map { |word, before| word if grammar.command?(word) && !before&.flag_awaiting_value&.any? }
    end

    def wanted? = @commands.first == HELP || @flags.include?(HELP)

    def topic = @commands.find { |command| command != HELP }
  end
end
