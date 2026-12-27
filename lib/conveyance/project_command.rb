# frozen_string_literal: true

module Conveyance
  class ProjectCommand < Data.define(:command, :kinds, :flags)
    def request
      stray = StrayForm.new(command:, forms: flags.forms(kinds)).to_s
      return Mistake.new(message: stray, command:) unless stray.empty?

      (command == "init") ? Init.new(command: words, quiet:, asks: !flags.set?("no-input")) : run
    end

    private def run = Run.new(action: flags.set?("dry-run") ? "dry-run" : command, move: words, quiet:)

    private def words = flags.words(kinds)

    private def quiet = flags.set?("quiet")
  end
end
