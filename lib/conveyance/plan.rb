# frozen_string_literal: true

module Conveyance
  class Plan
    def initialize(language, sources)
      @language = language
      @sources = sources
      @reading = language.read(sources)
      @pairing = Pairing.new(@reading)
    end

    def moves = @pairing.moves

    def problems
      @problems ||= begin
        found = @reading.problems + @pairing.problems
        (found.empty? ? differences : found).sort_by(&:place)
      end
    end

    def changes
      return {} if problems.any?

      revised.changes_since(@sources).sort_by { |file, _text| [implementation?(file) ? 1 : 0, file] }.to_h
    end

    private def implementation?(file) = moves.any? { |move| move.comment.place.file == file }

    private def revised = @revised ||= @sources.revise(moves.flat_map(&:edits))

    # A stopped run leaves a comment both in the implementation and on its
    # declaration, where a documentation tool prints it twice. The documentation
    # to match is the one without the copy.
    private def original = @sources.revise(moves.flat_map { |move| move.declaration.undocument })

    private def differences
      return [] if moves.empty?

      Proof.new(@language.render(original), @language.render(revised)).problems
    end
  end
end
