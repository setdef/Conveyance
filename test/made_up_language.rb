# frozen_string_literal: true

require_relative "test_helper"

# A language small enough to read at a glance, for the tests of Plan. A file
# in lib/ has a line for each comment, "NAME: TEXT" or "NAME,NAME: TEXT", and
# a line "!MESSAGE" for a problem. A file in sig/ has a line for each
# declaration, "NAME" or "NAME,NAME", with ": TEXT" when it is documented. A "~"
# in a text is rendered as "!" once the text is on a declaration, a declaration
# whose text is "Hidden." is left out, and one whose text is "Doubled." is there
# twice. The place of an entry is the last one that has its name. A comment whose
# text ends in "?" is documentation only when it is the first on its name. A
# comment whose text starts with "[" shows readers something that was hidden. For one that
# starts with "Apart.", a problem says why its names have no one declaration.
class MadeUpLanguage
  attr_reader :layout

  def initialize(layout: Conveyance::Layout.new(folders: %w[lib sig], patterns: %w[lib/**/*.txt sig/**/*.txt], given: {}, declaring: []))
    @layout = layout
  end

  # A line of a file in sig/.
  class Declared < Data.define(:place, :names, :text)
    def document(comment) = [rewrite("#{names.join(',')}: #{text}#{comment.text}")]

    def undocument = [rewrite(names.join(","))]

    private def rewrite(line) = Conveyance::Edit.new(place:, count: 1, lines: [line])
  end

  def read(sources)
    Conveyance::Reading.new(comments: comments(sources), declarations: declarations(sources), problems: problems(sources))
  end

  # A comment that starts with "Pinned." can be read, but not taken away.
  def objections(_sources, comments)
    pinned = comments.select { |comment| comment.text.start_with?("Pinned.") }
    pinned.map { |comment| comment.problem(["is pinned"]) }
  end

  def render(sources)
    commented = comments(sources).flat_map(&:claims).map { |claim| [claim.name, Conveyance::Entry.new(place: claim.place, text: claim.text)] }
    declared_entries(sources).merge(commented.to_h) { |_name, declaration, comment| declaration.with(text: comment.text + declaration.text) }
  end

  private def declared_entries(sources)
    declarations(sources).reject { |declaration| declaration.text == "Hidden." }.each_with_object({}) do |declaration, entries|
      entry = Conveyance::Entry.new(place: declaration.place, text: declaration.text.tr("~", "!"))
      declaration.names.each { |name| entries[name] = entry }
      entries["#{declaration.names.first} again"] = entry if declaration.text == "Doubled."
    end
  end

  private def comments(sources)
    all = every_comment(sources)
    all.reject { |comment| comment.text.end_with?("?") && all.find { |other| other.names == comment.names } != comment }
  end

  private def every_comment(sources)
    lines(sources, "lib/").reject { |_place, line| line.start_with?("!") }.map do |place, line|
      names, text = line.split(": ", 2)
      removal = Conveyance::Edit.new(place:, count: 1, lines: [])
      Conveyance::Comment.new(place:, names: names.split(","), explained: text.start_with?("Apart.") ? names.split(",") : [], notice: "", text:, lines: [text], homes: [place.file.sub("lib/", "sig/")], removal:, revealed: text.start_with?("[") ? "Readers see %s whole" : "")
    end
  end

  private def declarations(sources)
    lines(sources, "sig/").map do |place, line|
      name, text = line.split(": ", 2)
      Declared.new(place:, names: name.split(","), text: text.to_s)
    end
  end

  private def problems(sources)
    apart = comments(sources).select { |comment| comment.explained.any? }.map { |comment| comment.problem(["is apart"]) }
    apart + unreadable(sources)
  end

  private def unreadable(sources)
    lines(sources, "lib/").select { |_place, line| line.start_with?("!") }.map do |place, line|
      Conveyance::Problem.new(place:, message: line.delete_prefix("!"))
    end
  end

  private def lines(sources, folder)
    sources.select { |file, _text| file.start_with?(folder) }.flat_map do |file, text|
      text.lines(chomp: true).each_with_index.map { |line, index| [Conveyance::Place.new(file:, line: index + 1), line] }
    end
  end
end
