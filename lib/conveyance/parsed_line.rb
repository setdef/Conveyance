# frozen_string_literal: true

module Conveyance
  class ParsedLine
    def initialize(output)
      @flags = GivenFlags.new(output)
      @command = output.cmds[1]&.name
      @kinds = output.args.values.flat_map { |value| value.try_as_multi_string.to_a }.uniq
    end

    def request
      fault = @flags.fault
      return Mistake.new(message: fault, command: @command) if fault
      return VersionReport.new if @flags.set?("version")

      command = @command
      return Introduction.new unless command

      ProjectCommand.new(command:, words: CommandText.new(kinds: @kinds, form: @flags.form, folder: @flags.folder), flags: @flags).request
    end
  end
end
