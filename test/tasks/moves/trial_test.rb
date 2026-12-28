# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/project"
require_relative "../../../tasks/moves/reduction"
require_relative "../../../tasks/moves/ruby_comments"
require_relative "stand_in"

class MovesTrialTest < Minitest::Test
  include MovesStandIn

  def project(files = FILES) = Moves::Project.new(name: "till", files:, kind: %w[rdoc --as=written], language: Moves::RubyComments)

  def findings(conveyance) = Dir.mktmpdir { |folder| Moves::Trial.new(project, conveyance:, folder: File.join(folder, "project")).findings }

  def kinds(**) = findings(StandIn.new(**)).map(&:kind)

  def changed(path, before, after) = MOVED.merge(path => MOVED.fetch(path).sub(before, after))

  def test_finds_nothing_when_every_comment_is_on_its_declaration
    assert_empty kinds
  end

  def test_finds_what_a_move_does_to_the_text
    assert_equal ["words are lost", "the text isn't as it was written"], kinds(moved: changed("sig/till.rbs", " it back", ""))
    assert_equal ["the text isn't as it was written"], kinds(moved: changed("sig/till.rbs", "Pays it", "Pays  it"))
    assert_equal ["a file changed besides its comments"], kinds(moved: changed("lib/till.rb", "= 1", "= 2"))
    assert_equal ["a file changed besides its comments"], kinds(moved: changed("sig/till.rbs", "void", "nil"))
    assert_equal ["text came in that the run doesn't list"], kinds(moved: changed("sig/till.rbs", "end\n", "# Then.\nend\n"))
    assert_equal ["the comment is on another declaration"], kinds(out: LISTED.sub("#pay", "#refund"))
  end

  def test_finds_a_file_that_changes_without_a_move
    files = FILES.merge("lib/other.rb" => "x = 1\n")
    found = Dir.mktmpdir { |folder| Moves::Trial.new(project(files), conveyance: StandIn.new(moved: MOVED.merge("lib/other.rb" => "")), folder: File.join(folder, "project")).findings }

    assert_equal ["a file changed that no move is from"], found.map(&:kind)
  end

  def test_a_project_without_a_file_has_a_folder
    Dir.mktmpdir do |folder|
      project({}).write(File.join(folder, "project"))

      assert_path_exists File.join(folder, "project")
    end
  end

  def test_finds_a_run_that_ends_wrongly
    assert_equal ["a run didn't end by itself"], kinds(status: nil)
    assert_equal ["a run ended in the report of a fault"], kinds(status: 2, err: "conveyance: a fault in Conveyance: NoMethodError\n")
    assert_equal ["a run ended in the report of a fault"], kinds(status: 1)
    assert_equal ["a run printed something else than moves"], kinds(out: "Hello.\n")
    assert_equal ["a second run had something to do"], kinds(again: LISTED)
  end

  def test_finds_a_stopped_run_that_loses_something
    assert_equal ["a run went on when it was to be stopped"], kinds(cut_status: 0)
    assert_equal ["a stopped run left part of a file"], kinds(cut: { "sig/till.rbs" => "class" })
    assert_equal ["a stopped run lost comments"], kinds(cut: MOVED.slice("lib/till.rb"))
  end

  def test_goes_on_without_the_comments_that_a_run_stops_at
    stops = StandIn.new(status: 2, moved: {}, out: "", err: "lib/till.rb:3: Till#pay has no declaration.\n")

    assert_equal ["a run stopped at something else than a comment"], findings(stops).map(&:kind)
    assert_equal ["a run that stopped changed a file"], kinds(status: 2, err: "lib/till.rb:3: No.\n")
    assert_equal ["a run stopped at something else than a comment"], kinds(status: 2, moved: {}, err: "conveyance: No.\n")
    assert_equal "# Sells.\nclass Till\n  def pay = 1\nend\n", project.without([Moves::Place.new(path: "lib/till.rb", line: 3)]).files.fetch("lib/till.rb")
  end

  def test_a_directive_that_stays_leaves_the_text_as_it_was_written
    files = FILES.merge("lib/till.rb" => FILES.fetch("lib/till.rb").sub("  # Pays it back.\n", "  # Pays it back.\n  #\n  # rubocop:enable all\n"))
    moved = MOVED.merge("lib/till.rb" => "class Till\n  # rubocop:enable all\n  def pay = 1\nend\n")
    found = Dir.mktmpdir { |folder| Moves::Trial.new(project(files), conveyance: StandIn.new(moved:), folder: File.join(folder, "project")).findings }

    assert_empty found.map(&:to_s)
  end

  def test_a_line_that_stays_can_be_there_twice
    ["#---\n# Pays.\n#---\n", "#---\n# Pays.\n"].zip(["#---\n# Pays.\n", "# Pays.\n"]) do |comment, came|
      moved = { "lib/till.rb" => "#---\nclass Till\nend\n", "sig/till.rbs" => "#{came}class Till\nend\n" }
      till = project({ "lib/till.rb" => "#{comment}class Till\nend\n", "sig/till.rbs" => "class Till\nend\n" })
      found = Dir.mktmpdir { |folder| Moves::Trial.new(till, conveyance: StandIn.new(moved:, out: LISTED.lines.first), folder: File.join(folder, "project")).findings }

      assert_empty found.map(&:to_s)
    end
  end

  def test_a_project_without_a_comment_has_nothing_to_stop
    nothing = Moves::Project.new(name: "empty", files: { "lib/a.rb" => "x = 1\n" }, kind: %w[rdoc], language: Moves::RubyComments)

    assert_empty Dir.mktmpdir { |folder| Moves::Trial.new(nothing, conveyance: StandIn.new(moved: {}, out: ""), folder: File.join(folder, "project")).findings }
  end

  def test_makes_a_project_small_that_shows_a_finding
    files = { "lib/till.rb" => "class Till\n  # Pays back.\n  def pay = 1\n  x = 1\n  y = 1\nend\n", "sig/till.rbs" => "class Till\n  def pay: () -> void\nend\n", "lib/other.rb" => "x = 1\n" }
    place = Moves::Move.new(from: Moves::Place.new(path: "lib/till.rb", line: 2), name: "Till#pay", to: Moves::Place.new(path: "sig/till.rbs", line: 2))
    finding = Moves::Finding.new(kind: "words are lost", project: project(files), place:, detail: "back")
    small = Dir.mktmpdir { |folder| Moves::Reduction.new(finding, conveyance: Forgetful.new, folder: File.join(folder, "project")).project }

    assert_equal({ "lib/till.rb" => "  # Pays back.\n", "sig/till.rbs" => "  def pay: () -> void\n" }, small.files)
  end
end
