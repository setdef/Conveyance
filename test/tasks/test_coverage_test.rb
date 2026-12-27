# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/check"
require "json"
require "tmpdir"

class TestCoverageTest < Minitest::Test
  LOAD = "require #{File.expand_path('../../tasks/test_coverage', __dir__).dump}".freeze

  def setup
    @folder = Dir.mktmpdir
    FileUtils.mkdir_p(File.join(@folder, "lib"))
    File.write(File.join(@folder, "lib/shelf.rb"), "class Shelf\n  def fill\n    3\n  end\nend\n")
    File.write(File.join(@folder, "lib/till.rb"), "class Till\n  def pay\n    1\n  end\n\n  def close\n    2\n  end\nend\n")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def test_parts_that_run_every_line_between_them_are_enough
    measure(1, "Till.new.pay")
    measure(2, "Till.new.close")

    assert_predicate total(2), :passed?, total(2).words
  end

  def test_parts_that_leave_out_a_line_are_too_little
    2.times { |number| measure(number, "Till.new.pay") }

    refute_predicate total(2), :passed?
  end

  def test_an_area_answers_for_a_file_that_none_of_its_tests_loads
    measure(1, "Till.new.pay; Till.new.close")

    refute_predicate total(1, "lib/till.rb", "lib/shelf.rb"), :passed?
  end

  def test_a_part_that_stored_nothing_is_missed
    measure(1, "Till.new.pay; Till.new.close")

    assert_includes total(2).words, "Only 1 of 2 parts of the tests stored their coverage"
  end

  # As in rake test, which measures every area.
  def test_an_area_does_not_answer_for_one_that_the_same_process_measured_before
    measure(1, "Till.new.pay; Till.new.close")
    measure(1, "Shelf.new.fill", area: "store", file: "shelf")
    result = ruby("#{LOAD}; { shop: 'till', store: 'shelf' }.each { |area, file| TestCoverage.new(area.to_s, [%(lib/\#{file}.rb)]).check(1) }; puts 'over'")

    assert_predicate result, :passed?, result.words
  end

  # Runs +code+ as the part +number+ of the tests.
  private def measure(number, code, area: "shop", file: "till")
    result = ruby("#{LOAD}; TestCoverage.start('#{area}/#{number}'); require './lib/#{file}'; #{code}; puts 'over'")

    assert_predicate result, :passed?, result.words
  end

  private def total(count, *files)
    files = ["lib/till.rb"] if files.empty?
    ruby("#{LOAD}; TestCoverage.new('shop', #{files}).check(#{count}); puts 'over'")
  end

  private def ruby(code) = Check.new(name: "ruby", command: [{ "TEST_PART" => nil }, RbConfig.ruby, "-C", @folder, "-e", code], proof: /over/).result
end
