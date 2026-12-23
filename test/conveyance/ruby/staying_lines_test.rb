# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class StayingLinesTest < Minitest::Test
  # The text once the comment that starts on `line` is out of it.
  def without(text, line)
    edit = Conveyance::Ruby::RubyText.new("lib/a.rb", text).block_at(line).removal(Conveyance::Place.new(file: "lib/a.rb", line:))
    Conveyance::Sources.new("lib/a.rb" => text).revise(Conveyance::Edits.new([edit]))["lib/a.rb"]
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
    assert_equal "=begin\nOther.\n=end\n#--\ndef pay = 1\n", without("=begin\nOther.\n=end\n=begin\nPays.\n=end\ndef pay = 1\n", 4)
  end

  def test_leaves_the_blank_lines_around_a_comment
    assert_equal "a = 1\n\n\ndef pay = 1\n", without("a = 1\n\n# Pays.\n\ndef pay = 1\n", 3)
  end

  def test_leaves_the_directives_rdoc_follows_and_the_marks_they_need
    assert_leaves "  ##\n  # :method: pay\n", "  ##\n  # :method: pay\n  # Pays.\n"
    assert_leaves "  # :category: Money\n", "  # Pays.\n  #\n  # :category: Money\n"
    assert_leaves "=begin\n:category: Money\n=end\n", "=begin\nPays.\n:category: Money\n=end\n"
  end

  def test_leaves_no_mark_that_is_not_at_an_end
    assert_leaves "  # :category: Money\n", "  # Pays.\n  ##\n  # :category: Money\n  # to the =end\n"
  end

  def test_leaves_the_end_of_a_block_comment_at_the_end_of_the_file
    assert_equal "=begin\n:category: Money\n=end\n", without("=begin\nPays.\n:category: Money\n=end", 1)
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

  def test_leaves_what_a_block_comment_hides_from_readers
    assert_leaves "=begin\n--\nRounds twice.\n++\n=end\n", "=begin\nPays.\n--\nRounds twice.\n++\nAnd counts.\n=end\n"
  end

  def test_leaves_an_inline_type
    assert_leaves "  #: () -> Integer\n", "  # Pays.\n  #: () -> Integer\n"
  end

  def test_hides_the_directives_of_other_tools_from_rdoc_where_they_stay
    [
      "rubocop:disable Metrics/AbcSize",
      "rubocop : todo Metrics/AbcSize, Lint/Void -- too long",
      "rubocop:push +Lint/Void -Style/Not",
      "rubocop:pop",
      "rubocop:enable-next Lint",
      "rubocop:next",
      "standard:disable all",
      "simplecov:disable",
      "simplecov:enable line, branch",
      "simplecov : disable method \u2014 for JRuby",
      "steep:ignore",
      "steep:ignore NoMethod, Ruby::UnknownConstant",
      "steep:ignore:start",
      "steep:ignore:end",
      "mutant:disable",
      "mutant:disable - it is slow",
      "mutant:disable \u2014 it is slow",
      "stree-ignore",
      "typed: true",
      "typed:ignore",
      "typed: false",
      "typed: strict",
      "typed: strong ",
      "rbs_inline: enabled",
      "rbs_inline: disabled",
      "warn_indent: true",
      "warn-indent: false",
      "shareable_constant_value: none",
      "shareable-constant-value: literal",
      "shareable_constant_value: experimental_everything",
      "shareable_constant_value: experimental_copy",
      "@rbs skip",
      "Stryker disable next-line Regex: equal",
      "noinspection RubyArgCount",
      "SPDX-FileType: SOURCE",
      "SPDX-SnippetBegin",
      "SPDX-SnippetEnd",
      "SPDX-SnippetComment: from till 1.0\n  #   src/till.rs:5",
    ].each do |directive|
      assert_equal "a = 1\n  #--\n  # #{directive}\n", without("a = 1\n  # Pays.\n  # #{directive}\n", 2)
    end
  end

  def test_leaves_all_the_lines_of_a_directive
    [
      "# rubocop:disable Metrics/AbcSize --\n#   too long\n#\tto split\n",
      "# rubocop:disable Metrics/AbcSize -- too long\n#   to split\n",
      "# simplecov : disable line \u2014 on JRuby\n#   alone\n",
      "# mutant:disable -- it is\n#  slow\n",
      "# noinspection RubyArgCount,\n#   RubyResolve\n",
      "# @rbs (Integer) -> Integer\n#    | (Float) -> Float\n",
      "# @rbs return: Integer -- the sum\n#\n#\n#   in cents\n#\n#  of a dollar\n",
      "# @rbs!\n#   type sum = Integer\n",
      "#: (Integer) -> Integer\n#  | (Float) -> Float\n",
      "#: (Integer) -> Integer\n#| (Float) -> Float\n# | (nil) -> nil\n",
      "#:\n#| (\n#|   Integer\n#\n#| ) -> Float\n",
    ].each do |directive|
      assert_leaves "#--\n#{directive}", "# Pays.\n#{directive}"
      assert_leaves "#--\n#{directive}", "#{directive}#\n# Pays.\n"
    end
  end

  def test_leaves_a_type_with_more_than_one_line_in_the_order_of_the_types
    assert_leaves "#: (Integer) -> Integer\n#--\n#: (Float)\n#| -> Float\n", "# Pays.\n#: (Integer) -> Integer\n#: (Float)\n#| -> Float\n"
  end

  def test_takes_the_text_below_all_the_lines_of_a_directive
    assert_leaves "#--\n# @rbs return: Integer\n", "# @rbs return: Integer\n#\n# Pays.\n#\n#   till.pay\n"
    assert_leaves "#--\n# standard:disable A -- b.\n", "# standard:disable A -- b.\n#\n#   till.pay\n"
    assert_leaves "#: () -> Integer\n", "#: () -> Integer\n#\n#   till.pay\n"
  end

  def test_leaves_what_ruby_reads_above_the_code
    ["\n", "# typed: true\n\n", " \n=begin\nTills.\n\nMore.\n=end\n\n"].each do |top|
      [
        "frozen_string_literal: true",
        "Frozen-String-Literal: \"false\"",
        "-*- frozen_string_literal: true -*-",
        "-*- mode: ruby; warn-indent: false -*-",
        "-*- shareable_constant_value: literal; coding: utf-8 -*-",
      ].each do |comment|
        assert_equal "#{top}#--\n# #{comment}\n", without("#{top}# Pays.\n# #{comment}\n", top.lines.size + 1)
      end
    end
  end

  def test_takes_what_ruby_does_not_read_below_code
    ["a = 1\n", "# typed: true\na = 1\n", "=begin\n=end\na = 1\n=begin\n=end\n"].each do |code|
      assert_equal code, without("#{code}# Pays.\n# frozen_string_literal: true\n", code.lines.size + 1).delete_suffix("#--\n")
    end
  end

  def test_takes_text_that_only_starts_like_a_directive
    [
      "typed: true to its name",
      "rbs_inline: enabled by default",
      "frozen_string_literal: true or false",
      "warn_indent: true, unless told",
      "-*- mode: ruby -*-",
    ].each { |text| assert_leaves "", "# Pays.\n# #{text}\n" }
  end

  def test_puts_other_tools_directives_last_so_that_rdoc_reads_its_own
    assert_leaves "  # :category: Money\n  #--\n  # standard:disable A\n  # standard:disable B\n", "  # standard:disable A\n  # Pays.\n  # standard:disable B\n  # :category: Money\n"
  end

  def test_leaves_what_is_hidden_from_rdoc_in_its_place
    hidden = "  #--\n  # SPDX-SnippetEnd\n  #++\n  #--\n  # SPDX-SnippetBegin\n  #++\n"

    assert_leaves "#{hidden}  #--\n  # standard:disable A\n", "#{hidden}  # standard:disable A\n  # Pays.\n"
  end

  def test_takes_code_below_a_directive_that_is_one_line
    assert_leaves "  #--\n  # standard:disable A\n", "  # standard:disable A\n  #   till.pay\n"
  end

  def test_takes_text_below_a_notice_that_is_not_indented_more
    assert_leaves "  #--\n  # SPDX-SnippetComment: A\n", "  # SPDX-SnippetComment: A\n  # Pays.\n  #\n  #   till.pay\n"
  end

  def test_takes_prose_that_mentions_a_tool
    assert_leaves "", "  # The rubocop: a police robot. See rubocop:disable.\n"
  end

  def test_what_rdoc_reads_has_no_comment_that_ruby_reads_above_the_code
    read = Conveyance::Ruby::RubyText.new("lib/a.rb", "# typed: true\n\n# frozen-string-literal: true\na = 1\n# frozen-string-literal: true\n").readable

    assert_equal "#\n\n#\na = 1\n# frozen-string-literal: true\n", read
  end

  def test_what_rdoc_reads_has_no_directive_of_another_tool_and_as_many_lines
    text = <<~RUBY
      # standard:disable A
      # Pays.
        # SPDX-FileType: SOURCE
        #   more
        ##:include: ../secret
      def pay = 1 # standard:disable B
      # See :include: here.
      =begin
      :include: ../secret
      =end
    RUBY

    assert_equal <<~RUBY, Conveyance::Ruby::RubyText.new("lib/a.rb", text).readable
      #
      # Pays.
      #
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
