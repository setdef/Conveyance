# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class UndecidedTest < Minitest::Test
  READ = "RDoc reads every comment in a signature file as Markdown, so its pages would show that markup as text"

  def plan(comments, markup)
    files = { "lib/shop.rb" => "x = 1\n#{comments.map.with_index { |comment, index| "#{comment}A#{index} = 1\n" }.join}", "sig/shop.rbs" => comments.map.with_index { |_comment, index| "A#{index}: Integer\n" }.join, ".rdoc_options" => "markup: #{markup}\n" }
    Conveyance::Plan.new(Conveyance::Ruby.new(manner: Conveyance::Ruby::Undecided.new), Conveyance::Sources.new(files))
  end

  def assert_asks(misreading, *comments, markup: "rdoc")
    plan = plan(comments, markup)

    assert_equal [misreading, [], {}], [plan.misreading, plan.problems, plan.changes]
  end

  def test_asks_about_every_comment_in_another_markup_even_one_that_reads_the_same
    assert_asks "2 doc comments to move: 2 in RDoc's markup. #{READ}", "# Pays.\n", "# Takes +it+.\n"
    assert_asks "1 doc comment to move: 1 in RDoc's markup. #{READ}", "# Pays.\n", markup: "unknown"
    assert_asks "1 doc comment to move: 1 in TomDoc. #{READ}", "# Pays.\n", markup: "tomdoc"
  end

  def test_counts_each_markup
    assert_asks "3 doc comments to move: 2 in RD, 1 in RDoc's markup. #{READ}", "# Pays.\n", "# :markup: rdoc\n# Takes.\n", "# Lends.\n", markup: "rd"
  end

  def test_asks_about_a_comment_in_markdown_with_what_only_rdoc_reads
    markdown = "in Markdown with a directive of RDoc's, a hidden section, or a first line of only ##"

    assert_asks "4 doc comments to move: 4 #{markdown}. #{READ}, with the hidden sections of 1 of them", "##\n# Pays.\n", "# Pays.\n# :category: Money\n", "# Pays.\n#--\n# Ask.\n", "# :include: a.txt\n", "# Pays `it`.\n", markup: "markdown"
  end

  def test_moves_any_other_comment_in_markdown
    ["# Pays `it`.\n", "# Pays:\n# - in C#\n", "## Pays.\n"].each do |comment|
      plan = plan([comment], "markdown")

      assert_equal ["", "#{comment}A0: Integer\n"], [plan.misreading, plan.changes.fetch("sig/shop.rbs")]
    end
  end

  def test_counts_a_comment_on_two_names_once
    files = { "lib/shop.rb" => "class Till\n  # Pays.\n  attr_reader :a, :b\nend\n", "sig/shop.rbs" => "class Till\n  attr_reader a: Integer\n  attr_reader b: Integer\nend\n" }

    assert_match(/\A1 doc comment to move/, Conveyance::Plan.new(Conveyance::Ruby.new(manner: Conveyance::Ruby::Undecided.new), Conveyance::Sources.new(files)).misreading)
  end
end
