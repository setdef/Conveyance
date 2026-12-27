# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/test_parts"

class TestPartsTest < Minitest::Test
  FILES = %w[a b c d e].map { "test/#{it}_test.rb" }.freeze

  def test_every_file_is_in_one_part_and_neighbors_are_in_different_ones
    parts = TestParts.new(FILES, area: "shop", count: 2).checks.map { |check| check.command.last.scan(%r{test/\w+\.rb}) }

    assert_equal [%w[a c e], %w[b d]], (parts.map { |files| files.map { it[/\w(?=_test)/] } })
  end

  def test_each_part_stores_its_coverage_apart
    parts = TestParts.new(FILES, area: "shop", count: 2).checks

    assert_equal %w[shop/1 shop/2], (parts.map { |check| check.command.first.fetch("TEST_PART") })
  end

  def test_there_are_no_more_parts_than_files
    assert_equal 5, TestParts.new(FILES, area: "shop", count: 8).checks.size
  end

  def test_a_part_is_not_through_before_minitest_counts_its_tests
    proof = TestParts.new(FILES, area: "shop", count: 1).checks.first.proof

    assert_match proof, "Finished in 1 s\n\n12 runs, 40 assertions, 0 failures, 0 errors, 1 skips\n"
    refute_match proof, "12 runs, 40 assertions, 10 failures, 0 errors, 0 skips"
    refute_match proof, "Run options: --seed 1\n\n# Running:\n\n...."
  end

  def test_a_part_runs_its_tests_and_fails_on_a_warning
    Dir.mktmpdir do |folder|
      good = write(folder, "good_test.rb", "assert true")
      warned = write(folder, "warned_test.rb", "warn('careful')")

      assert_predicate TestParts.new([good], area: "shop", count: 1).checks.first.result, :passed?
      assert_match(/careful/, TestParts.new([warned], area: "shop", count: 1).checks.first.result.to_s)
    end
  end

  private def write(folder, name, body)
    File.join(folder, name).tap { |path| File.write(path, "class MadeUpTest < Minitest::Test\n  def test_it = #{body}\nend\n") }
  end
end
