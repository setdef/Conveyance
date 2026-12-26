# frozen_string_literal: true

module Conveyance
  class GivenFlags
    PROJECT = "project"

    private_constant :PROJECT

    def initialize(output)
      @values = output.flags.to_h { |flag, value| [flag.name, value.to_s] }
      @incomplete = output.flag_awaiting_value.map(&:name)
      # Usage's grammar drops a value given to a flag that doesn't take one.
      @dropping = output.tokens.reject { |token| token.roles.any?(Ferro::UsageLib::Parse::TokenRole::Value) }.map(&:word).grep(/=/)
    end

    def fault
      return "#{@dropping.first.to_s[/[^=]*/]} takes no value, so leave out what follows the =" if @dropping.any?
      return "-C needs a folder after it" if folder.empty? || @incomplete.include?(PROJECT)

      "--as needs a form after it: markdown or written" if @incomplete.any?
    end

    def folder = @values.fetch(PROJECT, ".")

    def form = @values["as"]

    def set?(name) = @values.key?(name)
  end
end
