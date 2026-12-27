# frozen_string_literal: true

module Conveyance
  class Outcome < Data.define(:language, :rewrite)
    def problems(moved)
      proof = Proof.new(before: language.render(rewrite.original), after: language.render(rewrite.finished))
      differences = proof.differences
      differences.empty? ? [] : Explanation.new(moved, uncovered, proof.before).problems(differences)
    end

    # A comment that documents nothing until the one before it leaves.
    private def uncovered = rewrite.restore(language.read(rewrite.finished).comments)
  end
end
