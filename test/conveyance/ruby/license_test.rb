# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../new_texts"
require "conveyance/ruby/tools"

# The notices below are examples. REUSE-IgnoreStart
class LicenseTest < Minitest::Test
  include NewTexts

  SIG = "class Till\n  def pay: () -> Integer\nend\n"

  # The marks of a snippet and its notice, as they stand in both files.
  START = <<-RUBY
  # SPDX-SnippetBegin
  # SPDX-License-Identifier: CC0-1.0
  # SPDX-SnippetCopyrightText: 2020 A
  # SPDX-SnippetComment: pay from till 1.0, issue #5
  #   src/till.rs:5
  RUBY

  def plan(lib, sig = SIG) = Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), Conveyance::Sources.new("lib/shop.rb" => lib, "sig/shop.rbs" => sig), left: NOTHING_LEFT)

  def assert_moves(expected_lib, expected_sig, lib)
    plan = plan(lib)

    assert_empty plan.problems.map(&:to_s)
    assert_equal [expected_lib, expected_sig], new_texts(plan).values_at("lib/shop.rb", "sig/shop.rbs")
    assert_empty plan(expected_lib, expected_sig).moves
  end

  def assert_stays(lib)
    plan = plan(lib)

    assert_equal [[], []], [plan.moves, plan.problems], lib
  end

  # The signature of a class whose method has a comment from the snippet.
  def covered(notice = START) = "class Till\n#{notice}\n  # Takes `it`.\n  #\n  # [SPDX-SnippetEnd]: #\n  def pay: () -> Integer\nend\n"

  def test_a_comment_in_a_snippet_takes_the_notice_with_it
    lib = "class Till\n#{START}\n  # Takes +it+.\n  def pay = 1\n  # SPDX-SnippetEnd\nend\n"

    assert_moves lib.sub("# Takes +it+.", "#--"), covered, lib
  end

  def test_a_snippet_can_start_right_above_a_comment
    lib = "class Till\n#{START}  # Takes +it+.\n  def pay = 1\n  # SPDX-SnippetEnd\nend\n"

    assert_moves "class Till\n  #--\n#{START}  def pay = 1\n  # SPDX-SnippetEnd\nend\n", covered, lib
  end

  def test_a_notice_hidden_from_rdoc_is_read_all_the_same
    lib = "class Till\n  #--\n  # SPDX-SnippetBegin\n  #\n  # SPDX-License-Identifier: CC0-1.0\n  #++\n\n  # Takes +it+.\n  def pay = 1\n  #--\n  # SPDX-SnippetEnd\n  #++\nend\n"

    assert_moves lib.sub("  # Takes +it+.\n", ""), covered("  # SPDX-SnippetBegin\n  # SPDX-License-Identifier: CC0-1.0\n"), lib
  end

  def test_a_comment_in_a_snippet_in_another_takes_the_inner_notice
    lib = "class Till\n  # SPDX-SnippetBegin\n  # SPDX-License-Identifier: MIT\n\n#{START}\n  # Takes +it+.\n  def pay = 1\n  # SPDX-SnippetEnd\n  # SPDX-SnippetEnd\nend\n"

    assert_moves lib.sub("# Takes +it+.", "#--"), covered, lib
  end

  def test_a_comment_after_a_snippet_in_another_takes_the_outer_notice
    lib = "class Till\n#{START}\n  # SPDX-SnippetBegin\n  # SPDX-License-Identifier: MIT\n\n  def take = 1\n  #SPDX-SnippetEnd\n\n  # Takes +it+.\n  def pay = 1\n  # SPDX-SnippetEnd\nend\n"

    assert_moves lib.sub("# Takes +it+.", "#--"), covered, lib
  end

  def test_a_snippet_can_end_and_another_start_right_above_a_comment
    lib = "class Till\n  # SPDX-SnippetBegin\n\n  def take = 1\n  # SPDX-SnippetEnd\n#{START}  # Takes +it+.\n  def pay = 1\n  # SPDX-SnippetEnd\nend\n"

    assert_moves lib.sub("  # Takes +it+.\n", "").sub("  # SPDX-SnippetEnd\n", "  #--\n  # SPDX-SnippetEnd\n"), covered, lib
  end

  def test_a_comment_after_a_snippet_is_not_in_it
    lib = "class Till\n#{START}\n  def take = 1\n  # SPDX-SnippetEnd\n  # SPDX-SnippetEnd\n\n  # Takes it.\n  def pay = 1\nend\n"

    assert_moves lib.sub("# Takes it.", "#--"), "class Till\n  # Takes it.\n  def pay: () -> Integer\nend\n", lib
  end

  def test_a_file_can_end_in_a_snippet
    lib = "class Till\n  ##\n  # :method: pay\nend\n#{START}\n##\n# :method: take\n# Takes it."
    plan = plan(lib, "class Object\n  def take: () -> Integer\nend\n")

    assert_equal [[], "\n#--\n"], [plan.problems, new_texts(plan).fetch("lib/shop.rb").lines.last(2).join]
  end

  def test_names_a_comment_that_a_snippet_ends_or_starts_in
    objection = ["lib/shop.rb:2: Till#pay has a comment that an SPDX snippet starts or ends in. Move that mark out of the comment."]

    assert_equal objection, plan("class Till\n  # Takes it.\n#{START}  def pay = 1\n  # SPDX-SnippetEnd\nend\n").problems.map(&:to_s)
    assert_equal objection, plan("class Till\n  # Takes it.\n  #\n  # SPDX-SnippetEnd\n  def pay = 1\nend\n").problems.map(&:to_s)
    assert_equal objection, plan("class Till\n#{START}  # Takes it.\n  # SPDX-SnippetEnd\n  def pay = 1\nend\n").problems.map(&:to_s)
  end

  def test_a_files_license_stays_in_the_file
    lib = "# SPDX-FileCopyrightText: 2026 A\n# SPDX-License-Identifier: MIT\n\n# Pays.\nclass Till\nend\n"

    assert_moves lib.sub("# Pays.", "#--"), "# Pays.\n#{SIG}", lib
  end

  def test_a_copyright_notice_with_a_blank_line_below_it_stays_in_the_file
    ["Copyright 2026 A", "Copyright (c) A", "COPYRIGHT: 2026", "copyright \u00a9 A", "(c) 2026 A", "(c)2026 A", "\u00a9 A", "Shop. Sells things.\n#\n# Copyright A"].each do |notice|
      assert_stays "# #{notice}\n# MIT licensed.\n\nclass Till\nend\n"
    end
    assert_stays "=begin\nCopyright 2026 A\n=end\n\nclass Till\nend\n"
    assert_stays "module Shop\n  # Copyright 2026 A\n\n  class Till\n  end\nend\n"
  end

  def test_names_a_comment_with_a_copyright_notice_in_it
    ["# Copyright 2026 A\n# Pays.\n", "# Pays.\n#\n# Copyright:: 2026 A\n"].each do |comment|
      assert_equal ["lib/shop.rb:1: Till has a copyright notice in its comment. Put the notice in another comment, with a blank line below it."], plan("#{comment}class Till\nend\n").problems.map(&:to_s)
    end
  end

  def test_moves_a_comment_with_an_example_of_a_copyright_notice
    assert_moves "class Till\nend\n", "# Prints:\n#\n#     # Copyright 2026 A\n#{SIG}", "# Prints:\n#\n#   # Copyright 2026 A\nclass Till\nend\n"
  end

  def test_moves_a_comment_that_only_mentions_a_copyright
    lib = "# Not (c), nor under a Copyright 2026.\n# copyright law and (c) apply.\n# Copyright is\nclass Till\nend\n"

    assert_moves "class Till\nend\n", "# Not (c), nor under a Copyright 2026.\n# copyright law and (c) apply.\n# Copyright is\n#{SIG}", lib
  end
end
# REUSE-IgnoreEnd
