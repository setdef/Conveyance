# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../new_texts"
require "conveyance/ruby/tools"

# The notices below are examples. REUSE-IgnoreStart
class AsWrittenTest < Minitest::Test
  include NewTexts

  def plan(lib, sig, **others)
    files = { "lib/shop.rb" => lib, "sig/shop.rbs" => sig, **others.transform_keys(&:to_s) }
    Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("written", nil), Conveyance::Sources.new(files), left: NOTHING_LEFT)
  end

  # A run on a method with `comment` puts `moved` on its declaration, leaves `left`,
  # and has nothing to do the next time.
  def assert_moves(moved, comment, left: "", **others)
    code = "  def pay = 1\nend\n"
    signature = "    def pay: () -> Integer\nend\n"
    plan = plan("class Till\n#{comment}#{code}", "class Till\n#{signature}", **others)

    assert_empty plan.problems.map(&:to_s), comment
    assert_equal ["class Till\n#{left}#{code}", "class Till\n#{moved}#{signature}"], new_texts(plan).values_at("lib/shop.rb", "sig/shop.rbs")
    assert_empty plan("class Till\n#{left}#{code}", "class Till\n#{moved}#{signature}", **others).moves
  end

  # The comment moves with every character after its margin.
  def assert_moves_whole(comment, **) = assert_moves(comment.gsub(/^ */, "    "), comment, **)

  def test_moves_each_character_whatever_the_markup_is
    comment = "  # Takes +it+, *now*:\n  #  - a_b <b>c</b>\n  #\n  #    code\n  #none\n  #\ttab  \n  # [a b] Pays.\n  # ~~~\n  #\n"

    [nil, "rdoc", "tomdoc", "rd", "markdown"].each do |markup|
      assert_moves_whole comment, ".rdoc_options": markup ? "markup: #{markup}\n" : ""
    end
  end

  def test_moves_a_first_line_of_only_hashes
    assert_moves_whole "  ##\n  # Pays.\n"
    assert_moves_whole "  ######\n  # Pays.\n  ######\n"
  end

  def test_moves_rdocs_directives_and_hidden_sections_with_the_comment
    assert_moves_whole "  # Pays.\n  #\n  # :call-seq:\n  #   pay(sum) -> true\n  #\n  # :category: Money\n  #--\n  # Ask the bank.\n  #++\n  # Then.\n"
    assert_moves_whole "  # Pays.\n  #--\n  # Ask the bank.\n"
  end

  def test_leaves_rdocs_directives_that_are_about_the_code_below
    assert_moves "    # Pays.\n    # :category: Money\n", "  # Pays.\n  # :category: Money\n  #\n  # :startdoc:\n", left: "  # :startdoc:\n"
  end

  def test_says_that_hidden_text_shows
    shown = "RDoc's pages show the text between #-- and #++ of %s, once it is in a signature file"

    { "# Pays.\n#--\n# Ask.\n" => shown, "# Pays.\n##--\n# Ask.\n" => shown, "# Pays.\n# :category: Money\n" => "", "# Pays.\n#--\n# standard:disable A\n" => "" }.each do |comment, revealed|
      assert_equal [revealed], plan("#{comment}LIMIT = 5\n", "LIMIT: Integer\n").moves.map { |move| move.comment.revealed }, comment
    end
  end

  def test_moves_yards_tags_and_directives
    assert_moves_whole "  # Pays.\n  # @param sum [Array<Integer>] the sum\n  # @!visibility private\n  # @abstract\n"
  end

  def test_moves_a_line_that_includes_a_file_and_opens_none
    assert_moves_whole "  # Pays.\n  # :include: ../../../../../../../../../../../../etc/hosts\n"
    assert_moves_whole "  # :include: gone.txt\n"
    assert_moves_whole "  ##:INCLUDE: gone.txt\n"
    assert_moves "    # :include: gone.txt\n", "=begin\n:include: gone.txt\n=end\n"
  end

  def test_gives_each_line_of_a_block_comment_a_hash
    assert_moves "    # Pays:\n    #\n    #   till.pay\n    #--\n    # Ask.\n    #++\n    # Then.\n    # -- a\n    # ++i\n    # now\n", "=begin rdoc\nPays:\n\n  till.pay\n--\nAsk.\n++\nThen.\n-- a\n++i\nnow\n=end\n"
  end

  def test_moves_an_example_of_a_block_comment
    assert_moves_whole "  # =begin\n  # Pays.\n  # =end\n"
    assert_moves "    # =begin\n    # =end\n", "  # =begin\n  # standard:disable A\n  # =end\n", left: "  #--\n  # standard:disable A\n"
  end

  def test_leaves_another_tools_directive
    assert_moves "    # Pays.\n", "  # Pays.\n  # standard:disable A\n", left: "  #--\n  # standard:disable A\n"
    assert_moves "    # Pays.\n    #\n    # Then.\n", "  # standard:disable A\n  #\n  #\n  # Pays.\n  #\n  # Then.\n  #\n  #\n  # typed: true\n", left: "  #--\n  # standard:disable A\n  # typed: true\n"
    assert_moves "    # Pays.\n", "  # Pays.\n  #: () -> Integer\n", left: "  #: () -> Integer\n"
  end

  def test_leaves_another_tools_directive_in_a_hidden_section
    assert_moves "    # Pays.\n    #--\n    # Ask.\n    #++\n", "  # Pays.\n  #--\n  # Ask.\n  # standard:disable A\n  #++\n", left: "  #--\n  # standard:disable A\n"
  end

  def test_leaves_a_hidden_section_that_is_only_for_other_tools
    [
      "  # standard:disable A\n",
      "  #\n  # standard:disable A -- too\n  #   long\n  # @rbs skip\n",
      "  # brakeman:ignore\n  #   because\n",
      "  # Pays. nosemgrep: a\n",
      "  # -*- mode: ruby -*-\n",
      "  #:() -> Integer\n  #\n  #   till.pay\n",
      "  #: () -> Integer\n  #| () -> Float\n",
      "",
    ].each do |lines|
      assert_moves "    # Pays.\n", "  # Pays.\n  #--\n#{lines}", left: "  #--\n#{lines}"
      assert_moves "    # Pays.\n    # Then.\n", "  # Pays.\n  #--\n#{lines}  #++\n  # Then.\n", left: "  #--\n#{lines}  #++\n"
    end
  end

  def test_takes_the_notice_of_a_snippet_along
    lib = "  # SPDX-SnippetBegin\n  # SPDX-License-Identifier: MIT\n\n  # Takes +it+.\n"
    notice = "    # SPDX-SnippetBegin\n    # SPDX-License-Identifier: MIT\n\n"

    assert_moves "#{notice}    # Takes +it+.\n    #\n    # [SPDX-SnippetEnd]: #\n", lib, left: "#{lib.lines.first(3).join}  #--\n"
  end

  def test_finishes_a_move_that_stopped
    lib = "class Till\n  ##\n  # Pays.\n  #\n  # standard:disable A\n  def pay = 1\n  # Most.\n  #\n  LIMIT = 5\nend\n"
    sig = "class Till\n  ##\n  # Pays.\n  def pay: () -> Integer\n  # Most.\n  #\n  LIMIT: Integer\nend\n"

    assert_equal({ "lib/shop.rb" => "class Till\n  #--\n  # standard:disable A\n  def pay = 1\n  LIMIT = 5\nend\n" }, new_texts(plan(lib, sig)))
  end

  def test_moves_a_hidden_section_on_a_class_and_a_constant
    lib = "##\n# Pays.\n#--\n# Ask.\nclass Till\n  # Most.\n  # :category: Money\n  LIMIT = 5\nend\n"
    plan = plan(lib, "class Till\n  LIMIT: Integer\nend\n")

    assert_empty plan.problems
    assert_equal "##\n# Pays.\n#--\n# Ask.\nclass Till\n  # Most.\n  # :category: Money\n  LIMIT: Integer\nend\n", new_texts(plan).fetch("sig/shop.rbs")
  end

  def test_stops_when_an_entry_would_have_another_comment
    lib = "x = 1\n# Emacs finds -*- mode: ruby -*- there.\nLIMIT = 5\n"

    assert_equal ["lib/shop.rb:2: LIMIT would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], plan(lib, "LIMIT: Integer\n").problems.map(&:to_s)
    assert_empty plan(lib, "\nLIMIT: Integer\n").problems
  end

  def test_asks_about_a_line_that_may_be_for_a_tool
    assert_match(/looks like a directive for a tool, brakeman:ignore/, plan("# Most.\n#--\n# Ask.\n# brakeman:ignore\nLIMIT = 5\n", "LIMIT: Integer\n").problems.join)
  end
end
# REUSE-IgnoreEnd
