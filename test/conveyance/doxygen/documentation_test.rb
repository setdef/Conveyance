# frozen_string_literal: true

require_relative "../../doxygen"

class DoxygenDocumentationTest < Minitest::Test
  Thing = Struct.new(:marks)

  def comment(text, number)
    span = Conveyance::Span.new(place: Conveyance::Place.new(file: "till.c", line: 1), before: "", text:, after: "")
    Conveyance::Doxygen::DocComment.new(span, Conveyance::Doxygen::Mark.new(number:), nil)
  end

  # What is documented by the words that Doxygen gives each of some things that are one.
  def documented(*texts)
    known = [comment("/** Pays.\n * Now. */", "0n1"), comment("/// Adds.", "0n2"), comment("/** Adds. */", "1n1")].to_h { |one| [one.mark, one] }
    Conveyance::Doxygen::Documented.new(texts.map { |text| Thing.new(Conveyance::Doxygen::Mark.in(text)) }, known)
  end

  def test_says_each_comment_once_in_any_order
    both = "Pays.\nNow."

    assert_equal "Adds.\n#{both}", documented("cvyb0n1e. cvyd0n1e", "cvyb0n1e cvyb0n2e cvyd0n2e").text
    assert_equal "Adds.", documented("cvyb0n2e cvyd0n2e", "cvyb1n1e cvyd1n1e").text
    assert_equal "", documented("Pays cvyb7n7e cvyd7n7e").text
    assert_equal %w[0n1 0n2], documented("cvyb0n1e", "cvyb0n2e cvyd0n1e").comments.map { |one| one.mark.number }
  end

  def test_a_comment_that_loses_a_part_reads_differently
    assert_equal "Adds. (in part)", documented("cvyb0n2e", "cvyb0n2e").text
    assert_equal "Adds. (in part)", documented("cvyd0n2e").text
  end
end
