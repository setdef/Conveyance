# frozen_string_literal: true

require_relative "../test_helper"

class SourcesTest < Minitest::Test
  def edit(line:, **) = Conveyance::Edit.new(place: Conveyance::Place.new(file: "lib/shop.rb", line:), **)

  def revise(text, *edits) = Conveyance::Sources.new("lib/shop.rb" => text).revise(Conveyance::Edits.new(edits))["lib/shop.rb"]

  def test_an_edit_replaces_lines
    assert_equal "a\nx\ny\nd\n", revise("a\nb\nc\nd\n", edit(line: 2, count: 2, lines: %w[x y]))
  end

  def test_an_edit_of_zero_lines_inserts_before_its_line
    assert_equal "a\nx\nb\n", revise("a\nb\n", edit(line: 2, count: 0, lines: %w[x]))
  end

  def test_edits_name_lines_as_they_were_before_any_edit
    first = edit(line: 1, count: 1, lines: [])
    last = edit(line: 3, count: 1, lines: %w[x y])

    assert_equal "b\nx\ny\n", revise("a\nb\nc\n", first, last)
    assert_equal "b\nx\ny\n", revise("a\nb\nc\n", last, first)
  end

  def test_inserted_lines_end_as_the_files_lines_do
    assert_equal "a\r\nx\r\nb\r\n", revise("a\r\nb\r\n", edit(line: 2, count: 0, lines: %w[x]))
  end

  def test_a_byte_order_mark_stays_at_the_start_of_the_file
    assert_equal "\uFEFFx\nb\n", revise("\uFEFFa\nb\n", edit(line: 1, count: 1, lines: %w[x]))
    assert_equal "\uFEFFx\na\n", revise("\uFEFFa\n", edit(line: 1, count: 0, lines: %w[x]))
  end

  def test_an_edit_given_twice_is_made_once
    twice = Array.new(2) { edit(line: 1, count: 0, lines: %w[x]) }

    assert_equal "x\na\n", revise("a\n", *twice)
  end

  def test_an_edit_leaves_the_other_files_and_the_original_alone
    sources = Conveyance::Sources.new("lib/shop.rb" => "a\n", "lib/till.rb" => "b\n")
    revised = sources.revise(Conveyance::Edits.new([edit(line: 1, count: 1, lines: [])]))

    assert_equal ["", "b\n"], [revised["lib/shop.rb"], revised["lib/till.rb"]]
    assert_equal "a\n", sources["lib/shop.rb"]
  end

  def test_the_changes_since_other_sources_are_the_files_whose_text_differs
    sources = Conveyance::Sources.new("lib/shop.rb" => "a\n", "lib/till.rb" => "b\n")
    revised = sources.revise(Conveyance::Edits.new([edit(line: 1, count: 1, lines: %w[c])]))

    assert_equal [Conveyance::Revision.new(file: "lib/shop.rb", before: "a\n", after: "c\n")], revised.changes_since(sources)
  end

  def test_each_file_is_read_with_newlines_alone
    read = Conveyance::Sources.new("b.rb" => "a\r\nb\r\n", "a.rb" => "c").map { |file, text| [file, text] }

    assert_equal [["b.rb", "a\nb\n"], ["a.rb", "c"]], read
  end
end
