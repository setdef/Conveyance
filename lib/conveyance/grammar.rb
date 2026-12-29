# frozen_string_literal: true

require "ferro/usage_lib"

module Conveyance
  class Grammar
    def initialize(spec_file)
      @spec = Ferro::UsageLib::Spec.parse_file(spec_file)
      @root = @spec.cmd
      @commands = @root.subcommands
      @values = AttachedValues.new(@root.flags)
    end

    def parse(words) = Ferro::UsageLib::Parse.parse_partial(@spec, [@spec.bin, *words.flat_map { |word| @values.delimit(word) }])

    def alone(word)
      parse([word])
    rescue Ferro::UsageLib::Miette::Error, EncodingError
      nil
    end

    def commands = @commands.keys

    def command?(word) = @commands.key?(word)

    def help_page(command) = Ferro::UsageLib::Docs::Cli.render_help(@spec, @commands.fetch(command.to_s, @root), true)
  end
end
