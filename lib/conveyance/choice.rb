# frozen_string_literal: true

module Conveyance
  class Choice
    attr_reader :root, :selection

    def initialize(session:, move:)
      @session = session
      @root = session.project_folder(move.folder)
      # A path that isn't there is a mistake on the command line, which stops the
      # run before the project is read.
      @selection = session.selection(move.paths, root)
      @moving = Moving.new(kinds: session.kinds, move:, root:)
    end

    def planning = Planning.new(languages:, project: root.project(leave: @moving.left), selection:)

    private def languages = @session.explaining(root) { @moving.languages }
  end
end
