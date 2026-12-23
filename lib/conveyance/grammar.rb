# frozen_string_literal: true

require "ferro/usage_lib"

module Conveyance
  class Grammar
    def initialize(spec_file)
      @spec = Ferro::UsageLib::Spec.parse_file(spec_file)
      @values = AttachedValues.new(@spec.cmd.flags)
    end

    def flags(words)
      ParsedFlags.new(parse(words)).read
    rescue Ferro::UsageLib::Miette::Error => error
      Mistake.refused(error.message)
    rescue EncodingError
      Mistake.new(message: "a word on the command line isn't valid UTF-8")
    end

    def asks_for_help?(word)
      parse([word]).flags.keys.any? { |flag| flag.name == "help" }
    rescue Ferro::UsageLib::Miette::Error, EncodingError
      false
    end

    def help_page = Ferro::UsageLib::Docs::Cli.render_help(@spec, @spec.cmd, true)

    private def parse(words) = Ferro::UsageLib::Parser.new(@spec).with_env({}).parse([@spec.bin, *words.map { |word| @values.delimit(word) }])
  end
end
