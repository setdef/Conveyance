# frozen_string_literal: true

module Conveyance
  class FlagFault
    def initialize(output, flags)
      @flags = flags
      @incomplete = output.flag_awaiting_value.map(&:name)
      # Usage's grammar drops a value given to a flag that doesn't take one.
      @dropping = output.tokens.filter_map { |token| token.word unless token.roles.any?(Ferro::UsageLib::Parse::TokenRole::Value) }.grep(/=/)
    end

    def to_s
      return "#{@dropping.first.to_s[/[^=]*/]} takes no value, so leave out what follows the =" if @dropping.any?
      return "-C needs a folder after it" if @flags.folder.empty? || @incomplete.include?("project")
      return "--only needs a file or folder after it" if @flags.paths.include?("") || @incomplete.include?("only")

      @incomplete.any? ? "--as needs a form after it: markdown or written" : ""
    end
  end
end
