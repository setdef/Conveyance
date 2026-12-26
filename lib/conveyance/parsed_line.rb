# frozen_string_literal: true

module Conveyance
  class ParsedLine
    def initialize(output)
      @flags = GivenFlags.new(output)
      @fault = FlagFault.new(output, @flags)
      @command = output.cmds[1]&.name
      @kinds = output.args.values.flat_map { |value| value.try_as_multi_string.to_a }.uniq
    end

    def request
      fault = @fault.to_s
      return Mistake.new(message: fault, command: @command) unless fault.empty?
      return VersionReport.new if @flags.set?("version")

      command = @command
      return Introduction.new unless command

      ProjectCommand.new(command:, words: CommandText.new(kinds: @kinds, form: @flags.form, folder: @flags.folder, paths: @flags.paths), flags: @flags).request
    end
  end
end
