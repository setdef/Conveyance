# frozen_string_literal: true

require_relative "../test_helper"

class AttemptsTest < Minitest::Test
  def attempts(*items)
    Conveyance::Attempts.new(items) do |item|
      raise Conveyance::FileError.about(item, "gone") if item.start_with?("lib")

      item.upcase
    end
  end

  def test_gives_what_every_other_item_gives_when_one_fails
    assert_equal %w[A B], attempts("a", "lib/a.rb", "b").results
  end

  def test_has_every_problem_once
    assert_equal ["lib/a.rb: gone.", "lib/b.rb: gone."], attempts("lib/a.rb", "a", "lib/b.rb", "lib/a.rb").problems.map(&:to_s)
    assert_empty attempts("a").problems
  end
end
