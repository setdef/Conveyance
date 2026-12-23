# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class StayingLinesTest < Minitest::Test
  # The text once the comment that starts on `line` is out of it.
  def without(text, line)
    comment = Conveyance::Ruby::RubyText.new(text:).comment_at(line)
    edit = Conveyance::Edit.new(place: Conveyance::Place.new(file: "lib/a.rb", line:), count: comment.size, lines: Conveyance::Ruby::StayingLines.new(comment).to_a)
    Conveyance::Sources.new("lib/a.rb" => text).revise([edit])["lib/a.rb"]
  end

  def assert_leaves(left, comment)
    assert_equal "#{left}  def pay = 1\n", without("#{comment}  def pay = 1\n", 1)
  end

  def test_takes_out_the_comment_and_nothing_else
    text = <<~RUBY
      class Till
        # Another.
        LIMIT = 5

        ##
        # Takes the money.
        #
        #   till.pay
        def pay
          # Counts it.
          count
        end
      end
    RUBY

    assert_equal text.lines.values_at(0..3, 8..).join, without(text, 5)
  end

  def test_takes_out_a_block_comment
    assert_leaves "", "=begin rdoc\nTakes the money.\n\n# Not a heading.\n=end\n"
    assert_equal "=begin\nOther.\n=end\ndef pay = 1\n", without("=begin\nOther.\n=end\n=begin\nPays.\n=end\ndef pay = 1\n", 4)
  end

  def test_leaves_the_blank_lines_around_a_comment
    assert_equal "a = 1\n\n\ndef pay = 1\n", without("a = 1\n\n# Pays.\n\ndef pay = 1\n", 3)
  end

  def test_leaves_the_directives_rdoc_follows_and_the_marks_they_need
    assert_leaves "  ##\n  # :method: pay\n", "  ##\n  # :method: pay\n  # Pays.\n"
    assert_leaves "  # :category: Money\n", "  # Pays.\n  #\n  # :category: Money\n"
    assert_leaves "=begin\n:category: Money\n=end\n", "=begin\nPays.\n:category: Money\n=end\n"
  end

  def test_leaves_a_call_sequence_with_the_lines_it_has
    assert_leaves "  # :call-seq:\n  #   pay(5)\n  #\n  #   pay(5, :cash)\n", "  # :call-seq:\n  #   pay(5)\n  #\n  #   pay(5, :cash)\n  #\n  # Pays.\n"
    assert_leaves "  # call-seq: pay(5)\n", "  # call-seq: pay(5)\n  # Pays.\n"
  end

  def test_takes_text_that_only_looks_like_a_directive
    assert_leaves "", "  # :cash:: with coins\n  # \\:method: is escaped, and call :pay: twice\n"
  end

  def test_leaves_what_rdoc_hides_from_readers
    assert_leaves "  #--\n  # Rounds twice.\n  #++\n", "  # Pays.\n  #--\n  # Rounds twice.\n  #++\n  # And counts.\n"
    assert_leaves "  #--\n  # Rounds twice.\n", "  # Pays.\n  #--\n  # Rounds twice.\n"
    assert_leaves "", "  # Pays.\n  # --\n  # Not hidden.\n"
  end

  def test_leaves_an_inline_type
    assert_leaves "  #: () -> Integer\n", "  # Pays.\n  #: () -> Integer\n"
  end

  def test_hides_the_directives_of_other_tools_from_rdoc_where_they_stay
    [
      "rubocop:disable Metrics/AbcSize",
      "standard:disable all",
      "steep:ignore",
      "typed: true",
      "rbs_inline: enabled",
      "@rbs skip",
      "Stryker disable next-line Regex: equal",
      "noinspection RubyArgCount",
      "SPDX-FileType: SOURCE",
      "frozen_string_literal: true",
    ].each do |directive|
      assert_leaves "  #--\n  # #{directive}\n", "  # Pays.\n  # #{directive}\n"
    end
  end

  def test_puts_other_tools_directives_last_so_that_rdoc_reads_its_own
    assert_leaves "  # :category: Money\n  #--\n  # standard:disable A\n  # standard:disable B\n", "  # standard:disable A\n  # Pays.\n  # standard:disable B\n  # :category: Money\n"
  end

  def test_takes_prose_that_mentions_a_tool
    assert_leaves "", "  # The rubocop: a police robot. See rubocop:disable.\n"
  end

  def test_what_rdoc_reads_has_no_directive_of_another_tool_and_as_many_lines
    text = <<~RUBY
      # standard:disable A
      # Pays.
        # SPDX-FileType: SOURCE
        ##:include: ../secret
      def pay = 1 # standard:disable B
      # See :include: here.
      =begin
      :include: ../secret
      =end
    RUBY

    assert_equal <<~RUBY, Conveyance::Ruby::StayingLines.hide(text)
      #
      # Pays.
      #
      #
      def pay = 1 # standard:disable B
      # See :include: here.
      =begin
      #
      =end
    RUBY
  end
end
