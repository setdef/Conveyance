# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/check"
require_relative "../../../tasks/moves/project"
require_relative "../../../tasks/moves/ruby_comments"
require_relative "stand_in"

class MovesCheckTest < Minitest::Test
  LIB = "class Till\n  # Pays +it+.\n  def pay = 1\n\n  # The rate.\n  RATE = 5\nend\n"

  def project(name, lib = LIB)
    files = { "lib/till.rb" => lib, "sig/till.rbs" => "class Till\n  def pay: () -> void\n\n  RATE: Integer\nend\n" }
    Moves::Project.new(name:, files:, kind: %w[rdoc --as=markdown], language: Moves::RubyComments)
  end

  def check(*projects, **)
    out = StringIO.new
    passed = Moves::Check.new(projects, at_once: 2, out:, **).pass?
    [passed, out.string]
  end

  def test_passes_what_conveyance_moves
    passed, words = check(project("till"))

    assert passed, words
    assert_equal "till rdoc --as=markdown: 2 moved, 0 stopped\nIn all, 2 moved, 0 stopped, and 0 findings.\n", words
  end

  def test_shows_a_small_project_for_what_it_finds
    passed, words = check(project("one", "class Till\n  # Pays back.\n  def pay = 1\n  RATE = 5\nend\n"), conveyance: MovesStandIn::Forgetful.new)

    refute passed
    assert_includes words, "one rdoc --as=markdown: lib/till.rb:2 (Till#pay): words are lost\n  back\n"
    assert_includes words, "with conveyance move rdoc --as=markdown:\n\nlib/till.rb:\n      # Pays back.\n\nsig/till.rbs:\n      def pay: () -> void\n"
  end

  # Lists moves that aren't there.
  class Boastful
    def call(*)
      moves = (1..7).map { |number| "lib/till.rb:#{number}00: Till -> sig/till.rbs:2\n" }
      Moves::Answer.new(out: moves.join, err: "", status: 0)
    end

    alias stop_after call
  end

  def test_prints_the_first_findings_of_many
    _passed, words = check(project("till"), conveyance: Boastful.new)

    assert_equal 5, words.scan("(Till): the run lists a line that isn't there").size
    assert_match(/^and \d+ more findings$/, words)
  end

  def test_fails_when_runs_stop_at_many_comments
    passed, words = check(project("till", LIB.sub("The rate.", "@type: Integer\n  # brakeman:ignore")))

    refute passed
    assert_equal "till rdoc --as=markdown: 1 moved, 1 stopped\nIn all, 1 moved, 1 stopped, and 0 findings.\nRuns stopped at too many comments. At most 5% may stop one.\n", words
  end

  def test_a_run_that_goes_on_too_long_is_ended
    Dir.mktmpdir do |folder|
      program = File.join(folder, "forever.rb")
      File.write(program, "sleep")

      assert_nil Moves::Conveyance.new(program:, seconds: 0.5).call(folder, "move").status
    end
  end
end
