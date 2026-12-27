# frozen_string_literal: true

module Conveyance
  class ProjectCommand < Data.define(:command, :kinds, :flags)
    def request
      stray = StrayForm.new(command:, forms:).to_s
      return Mistake.new(message: stray, command:) unless stray.empty?

      (command == "init") ? Init.new(command: words, quiet:, asks: !flags.set?("no-input")) : run
    end

    private def run = Run.new(action: flags.set?("dry-run") ? "dry-run" : command, move: words, quiet:)

    private def words = CommandText.new(kinds:, forms: forms.by_kind, folder: flags.folder, paths: flags.paths)

    private def forms = GivenForms.new(kinds:, values: flags.forms)

    private def quiet = flags.set?("quiet")
  end
end
