# frozen_string_literal: true

module Conveyance
  class ProjectCommand < Data.define(:command, :words, :flags)
    def request
      return Mistake.new(message: StrayForm.new(command:, words:).to_s, command:) if words.form && !words.kinds.include?("rdoc")

      (command == "init") ? Init.new(command: words, quiet:, asks: !flags.set?("no-input")) : run
    end

    private def run = Run.new(action: flags.set?("dry-run") ? "dry-run" : command, move: words, quiet:)

    private def quiet = flags.set?("quiet")
  end
end
