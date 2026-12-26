# frozen_string_literal: true

module Conveyance
  class ProjectCommand < Data.define(:command, :words, :flags)
    def request
      form = words.form
      return Mistake.new(message: "--as needs a kind of comment: conveyance #{command} rdoc --as=#{form}", command:) if form && words.kinds.empty?

      (command == "init") ? Init.new(command: words, quiet:) : run
    end

    private def run = Run.new(action: flags.set?("dry-run") ? "dry-run" : command, move: words, quiet:)

    private def quiet = flags.set?("quiet")
  end
end
