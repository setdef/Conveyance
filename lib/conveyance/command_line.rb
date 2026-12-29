# frozen_string_literal: true

module Conveyance
  class CommandLine
    GRAMMAR = Grammar.new(File.expand_path("../../conveyance.usage.kdl", __dir__))

    private_constant :GRAMMAR

    def initialize(words)
      @words = words
      @help = HelpSearch.new(words, GRAMMAR)
      @topic = @help.topic
    end

    def request
      # Help wins over every mistake.
      return Help.new(page: GRAMMAR.help_page(@topic)) if @help.wanted?

      ParsedLine.new(GRAMMAR.parse(@words)).request
    rescue Ferro::UsageLib::Miette::Error => error
      mistake(refusal(error.message).to_s)
    rescue EncodingError
      mistake("a word on the command line isn't valid UTF-8")
    end

    private def refusal(reason)
      # A flag in front of the command isn't read as one of the command's.
      front = @words.take_while { |word| word != @topic }
      command = @topic unless front.any? { |word| reason.end_with?(word) }
      Refusal.new(reason:, command:, commands: GRAMMAR.commands)
    end

    private def mistake(message) = Mistake.new(message:, command: @topic)
  end
end
