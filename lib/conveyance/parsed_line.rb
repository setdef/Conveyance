# frozen_string_literal: true

module Conveyance
  class ParsedLine
    UNSAID = "say what to %<command>s, and how it moves: conveyance %<command>s rdoc --as=markdown, for pages that RDoc builds, or --as=written, for pages that YARD builds"

    private_constant :UNSAID

    def initialize(output)
      @flags = GivenFlags.new(output)
      @command = output.cmds[1]&.name
      @kinds = output.args.values.flat_map { |value| value.try_as_multi_string.to_a }.uniq
    end

    def request
      fault = @flags.fault
      return Mistake.new(message: fault, command: @command) if fault
      return VersionReport.new if @flags.set?("version")

      @command&.then { |command| run(command) } || Introduction.new
    end

    private def run(command)
      form = @flags.form
      return Mistake.new(message: format(UNSAID, command:), command:) unless form && @kinds.any?

      Run.new(action: @flags.set?("dry-run") ? "dry-run" : command, move: CommandText.new(kinds: @kinds, form:, folder: @flags.folder), quiet: @flags.set?("quiet"))
    end
  end
end
