# frozen_string_literal: true

require_relative "alignment"
require_relative "finding"
require_relative "intended"
require_relative "words"

module Moves
  # What a move did to the files of a project, compared with what they said before.
  # It goes by the text of the files and by what the run lists, and not by what
  # Conveyance finds when it compares the documentation, since a fault can be there.
  class Audit
    def initialize(project, after, moves)
      @project = project
      @after = after
      @moves = moves
      @language = project.language
    end

    def findings
      nowhere = @moves.reject { |move| [move.from, move.to].all? { |place| there?(place) } }
      return nowhere.map { |move| Finding.new(kind: "the run lists a line that isn't there", project: @project, place: move, detail: move.to.to_s) } if nowhere.any?

      @added = @project.files.keys.grep(@language::SIGNATURES).to_h { |path| [path, aligned(path).added] }
      @left = @moves.map(&:from).uniq.group_by(&:path).to_h { |path, places| [path, left(path, places)] }
      strays + others + @moves.flat_map { |move| faults(move).map { |kind, detail| finding(kind, move, detail) } }
    rescue Alignment::Broken => error
      [Finding.new(kind: "a file changed besides its comments", project: @project, place: @path, detail: error.message)]
    end

    private def there?(place) = place.line.between?(1, @project.files.fetch(place.path, "").lines.size)

    private def aligned(path)
      @path = path
      Alignment.new(@project.files.fetch(path), @after.fetch(path))
    end

    private def left(path, places) = aligned(path).left(places.to_h { |place| [place.line, @language.height(lines(path), place.line - 1)] })

    private def lines(path) = @project.files.fetch(path).delete_prefix("\uFEFF").lines

    # Text in a signature file that no line of the listing accounts for.
    private def strays
      listed = @moves.map { |move| Place.new(path: move.to.path, line: top(move)) }
      @added.flat_map do |path, added|
        places = added.keys.map { |line| Place.new(path:, line:) } - listed
        places.map { |place| Finding.new(kind: "text came in that the run doesn't list", project: @project, place:, detail: added.fetch(place.line).join) }
      end
    end

    # Files that no comment comes from or goes to, which stay as they were.
    private def others
      paths = @project.files.keys.grep_v(@language::SIGNATURES) - @left.keys
      changed = paths.reject { |path| @after.fetch(path) == @project.files.fetch(path) }
      changed.map { |path| Finding.new(kind: "a file changed that no move is from", project: @project, place: path, detail: "") }
    end

    private def faults(move)
      comment, stayed, came = [comment(move), @left.dig(move.from.path, move.from.line), @added.dig(move.to.path, top(move)).to_a]
      declaration = @language.declaration(lines(move.to.path), move.to.line)
      {
        "words are lost" => lost(comment, stayed + came, move),
        "the text isn't as it was written" => (altered(comment, stayed, came) unless @project.kind.include?("--as=markdown")),
        "the comment is on another declaration" => (declaration unless @language.declares?(declaration, move.name)),
      }.compact
    end

    private def top(move) = @language.top(lines(move.to.path), move.to.line)

    private def comment(move)
      lines = lines(move.from.path)
      index = move.from.line - 1
      lines[index, @language.height(lines, index)]
    end

    private def lost(comment, found, move)
      wanted = Intended.kept_words(@language.said(comment).join, tomdoc: tomdoc?(move))
      missing = Words.new(wanted).missing_in(Words.new(found.join))
      missing.join(" ") if missing.any?
    end

    private def tomdoc?(move) = @project.files.values_at(".rdoc_options", move.from.path).compact.any?(/markup: *tomdoc/)

    # What was to be there, when it isn't there as it was written.
    private def altered(comment, stayed, came)
      wanted, found, kept = [comment, came, stayed].map { |lines| @language.said(lines) }
      wanted, found, kept = [wanted, found, kept].map { |lines| Intended.sure_lines(lines) } if kept.any?
      # When a line that stays is there twice, either can be the one.
      texts = [wanted, wanted.reverse].map { |lines| without(kept, lines) }
      texts = [texts.first, texts.last.reverse].map(&:join)
      texts.first if texts.none? { |text| found.join.include?(text.chomp) }
    end

    private def without(kept, lines) = kept.reduce(lines) { |left, line| (index = left.index(line)) ? left.first(index) + left.drop(index + 1) : left }

    private def finding(kind, move, detail)
      Finding.new(kind:, project: @project, place: move, detail: "#{detail}\nin:\n#{comment(move).join}")
    end
  end
end
