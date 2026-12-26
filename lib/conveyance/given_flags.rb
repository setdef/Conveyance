# frozen_string_literal: true

module Conveyance
  class GivenFlags
    PROJECT = "project"
    FORM = "as"

    private_constant :PROJECT, :FORM

    def initialize(output)
      @values = output.flags.to_h { |flag, value| [flag.name, value.to_s] }
      @incomplete = output.flag_awaiting_value.map(&:name)
      # Usage's grammar drops a value given to a flag that doesn't take one.
      @dropping = output.tokens.reject { |token| token.roles.any?(Ferro::UsageLib::Parse::TokenRole::Value) }.map(&:word).grep(/=/)
    end

    def fault
      return "#{@dropping.first.to_s[/[^=]*/]} takes no value, so leave out what follows the =" if @dropping.any?

      "-C needs a folder after it" if folder.empty? || @incomplete.include?(PROJECT)
    end

    def folder = @values.fetch(PROJECT, ".")

    def form = (@values[FORM] unless @incomplete.include?(FORM))

    def set?(name) = @values.key?(name)
  end
end
