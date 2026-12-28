# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/answer"
require_relative "../../../tasks/moves/recorded"

class MovesRecordedTest < Minitest::Test
  RECORD = "till.c:3 -> till.h:1\ntill.c:7 -> till.h:4\n"

  def move(from, to)
    Moves::Move.new(from: Moves::Place.new(path: "till.c", line: from), name: "till_pay", to: Moves::Place.new(path: "till.h", line: to))
  end

  # The faults of a run that listed +moves+, and what it wrote down.
  def faults(*moves)
    Dir.mktmpdir do |folder|
      file, found = [File.join(folder, "till.txt"), File.join(folder, "tmp", "till.txt")]
      File.write(file, RECORD)
      faults = Moves::Recorded.new(file:, found:).faults(nil, Moves::Outcome.new(after: {}, messages: [], moves:))
      [faults.to_h { |kind, lines| [kind.gsub(folder, ""), lines] }, (File.read(found) if File.file?(found))]
    end
  end

  def test_finds_nothing_when_the_moves_are_those_of_the_record
    assert_equal [{}, nil], faults(move(7, 4), move(3, 1))
  end

  def test_finds_each_comment_that_moves_no_more
    kinds, found = faults(move(3, 1))

    assert_equal({ "1 comments don't move as they did, and /tmp/till.txt lists what moves now" => ["till.c:7 -> till.h:4"] }, kinds)
    assert_equal "till.c:3 -> till.h:1\n", found
  end

  def test_finds_a_comment_that_goes_elsewhere_and_one_that_is_new
    kinds, = faults(move(3, 1), move(7, 9))

    assert_equal [["till.c:7 -> till.h:4"], ["till.c:7 -> till.h:9"]], kinds.values
    assert_equal ["1 comments don't move as they did, and /tmp/till.txt lists what moves now", "1 comments move that /till.txt doesn't list, and /tmp/till.txt lists what moves now"], kinds.keys
  end
end
