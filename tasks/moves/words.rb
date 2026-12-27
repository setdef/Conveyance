# frozen_string_literal: true

module Moves
  # The words of some text, each a run of letters and digits. Markup can come to
  # divide one, as in `w[1](https://example.com)`, so what counts is that the
  # letters of a word still follow each other.
  class Words
    WORD = /[[:alnum:]]+/

    def initialize(text)
      @text = text
    end

    # Those that +other+ lacks, or has less often.
    def missing_in(other) = counts.select { |word, count| other.count(word) < count }.keys

    def count(word)
      whole = counts.fetch(word, 0)
      whole.zero? ? letters.scan(word).size : whole
    end

    protected def counts = @counts ||= @text.scan(WORD).tally

    protected def letters = @letters ||= @text.gsub(/[^[:alnum:]]/, "")
  end
end
