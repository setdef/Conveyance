# frozen_string_literal: true

require_relative "audit"
require_relative "finding"

module Moves
  # Moves the comments of a project, and looks for what issue #109 says that no move
  # does. +folder+ is where the files go.
  class Trial
    # How many files a move changes at most in a small project.
    SMALL = 10

    # How many comments a finding shows at most.
    DETAILS = 10

    def initialize(project, conveyance:, folder:)
      @project = project
      @conveyance = conveyance
      @folder = folder
      @messages = []
    end

    attr_reader :project

    # How many moves there were.
    def moved = @moves.to_a.size

    def findings = found.to_a

    # Whether there is a finding of +kind+. Looks no further once there is one.
    def show?(kind) = found.any? { |finding| finding.kind == kind }

    private def found
      # Each time around, a project has fewer comments.
      loop do
        answer = move
        return faults(answer) unless answer.stopped?
        return [finding("a run that stopped changed a file", answer.err)] if @project.read(@folder) != @project.files
        less = @project.without(answer.problems)
        return [finding("a run stopped at something else than a comment", answer.err)] if less.files == @project.files

        @project = less
        @messages.concat(answer.err.lines(chomp: true).grep(/\A\S+:\d+: /))
      end
    end

    private def move
      @project.write(@folder)
      @conveyance.call(@folder, "move", *@project.kind)
    end

    private def faults(answer)
      return [finding("a run didn't end by itself", answer.err)] unless answer.status
      return [finding("a run ended in the report of a fault", answer.err)] unless answer.done?

      @moves = answer.moves
      return [finding("a run printed something else than moves", answer.out)] if @moves.include?(nil)

      after = @project.read(@folder)
      searches = [-> { Audit.new(@project, after, @moves).findings }, -> { from_origin(Outcome.new(after:, messages: @messages, moves: @moves)) }, -> { again(after) }, -> { interrupted(after) }]
      searches.lazy.flat_map(&:call)
    end

    private def from_origin(outcome)
      faults = @project.origin&.faults(@project, outcome).to_h
      faults.map { |kind, details| Finding.new(kind:, project: @project, place: nil, detail: details.first(DETAILS).join("\n"), shrinks: false) }
    end

    private def again(after)
      answer = @conveyance.call(@folder, "check", *@project.kind)
      return [] if answer.done? && answer.out.empty? && @project.read(@folder) == after

      [finding("a second run had something to do", answer.out + answer.err)]
    end

    # Stops a move halfway, and in a small project also after the first file and before
    # the last. Each takes two runs.
    private def interrupted(after)
      changed = after.count { |path, text| text != @project.files.fetch(path) }
      [changed / 2, *([1, changed - 1] if changed <= SMALL)].select { |files| files.between?(1, changed) }.uniq.flat_map { |files| interrupted_after(files, after) }
    end

    private def interrupted_after(files, after)
      @project.write(@folder)
      stopped = @conveyance.stop_after(files, @folder, "move", *@project.kind)
      return [finding("a run went on when it was to be stopped", stopped.err)] unless stopped.cut_off?

      now = @project.read(@folder)
      broken = now.reject { |path, text| [after, @project.files].any? { |files| files.fetch(path) == text } }.keys
      gone = @moves.select { |move| now.fetch(move.from.path) == after.fetch(move.from.path) && now.fetch(move.to.path) != after.fetch(move.to.path) }
      finished = @conveyance.call(@folder, "move", *@project.kind)
      done = finished.done? && @project.read(@folder) == after
      {
        "a stopped run left part of a file" => broken,
        "a stopped run lost comments" => gone,
        "the next run didn't finish a stopped one" => (done ? [] : [finished.err]),
      }.reject { |_kind, found| found.empty? }.map { |kind, found| finding(kind, found.join("\n")) }
    end

    private def finding(kind, detail) = Finding.new(kind:, project: @project, place: nil, detail:)
  end
end
