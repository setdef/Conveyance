# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../new_texts"
require "conveyance/ruby/tools"
require "minitest/mock"

class AsMarkdownTest < Minitest::Test
  include NewTexts

  # Where readers find what `comment` hid from them.
  def revealed(comment, markup = "rdoc")
    files = { "lib/shop.rb" => "x = 1\n#{comment}LIMIT = 5\n", "sig/shop.rbs" => "LIMIT: Integer\n", ".rdoc_options" => "markup: #{markup}\n" }
    Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), Conveyance::Sources.new(files), left: NOTHING_LEFT).moves.map { |move| move.comment.revealed }
  end

  # What a run puts on the declaration of a method with `comment`, without the `# `.
  def moved(comment, markup = "rdoc")
    lib = "class Till\n#{comment.gsub(/^#/, '  #')}  def pay = 1\nend\n"
    files = { "lib/shop.rb" => lib, "sig/shop.rbs" => "class Till\n  def pay: () -> Integer\nend\n", ".rdoc_options" => "markup: #{markup}\n" }
    plan = Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), Conveyance::Sources.new(files), left: NOTHING_LEFT)

    assert_empty plan.problems.map(&:to_s), comment
    new_texts(plan).fetch("sig/shop.rbs").lines[1...-2].map { |line| line.delete_prefix("  #").delete_prefix(" ") }.join
  end

  def assert_moves(markdown, comment, markup = "rdoc") = assert_equal(markdown, moved(comment, markup))

  # What RDoc prints for some Markdown.
  def page(markdown)
    comment = RDoc::Comment.new(markdown)
    comment.format = "markdown"
    comment.parse.accept(RDoc::Markup::ToHtml.new)
  end

  def test_converts_a_comment_in_any_other_markup
    assert_moves "Takes `it`.\n", "# Takes +it+.\n"
    assert_moves "Takes `it`.\n", "# Takes (({it})).\n", "rd"
    assert_moves "Takes `it`.\n", "# Public: Takes +it+.\n", "tomdoc"
  end

  def test_leaves_out_a_first_line_of_only_hashes
    assert_moves "Takes `it`.\n", "##\n# Takes +it+.\n"
    assert_moves "Takes `it`.\n", "##\n# Takes `it`.\n", "markdown"
  end

  def test_a_comment_that_rdoc_reads_right_moves_as_it_is
    ["#  Takes `it`,\n# now\n#and *then*.  \n#\n# + a\n#\n# ## B\n#\n", "# Takes C#\n#now\n", "## Takes\n#  now\n#it\n"].each do |comment|
      assert_moves comment.gsub(/^# ?/, ""), comment, "markdown"
    end
  end

  def test_a_hidden_section_is_in_the_page_unseen
    note = "<!--\nAsk the *bank*:\n\n  now\n-->"

    assert_moves "Takes `it`.\nThen.\n\n#{note}\n", "# Takes +it+.\n#--\n# Ask the *bank*:\n#\n#   now\n#++\n# Then.\n"
    assert_moves "Takes `it`.\n\n#{note}\n", "# Takes `it`.\n#\n#--\n# Ask the *bank*:\n#\n#   now\n", "markdown"
    assert_equal "\n<p>Pays.</p>\n#{note}", page("Pays.\n\n#{note}").chomp
  end

  def test_hidden_sections_are_together_and_cannot_end_early
    assert_moves "Pays.\nMore.\n\n<!--\na --&gt; b --&gt;\nc\n-->\n", "# Pays.\n#---\n# a --> b -->\n#++\n# More.\n#--\n# c\n#++\n"
  end

  def test_no_text_in_a_hidden_section_ends_the_html_comment_around_it
    # Browsers end a comment at --!> too.
    assert_moves "Pays.\n\n<!--\na --!&gt; b --&gt; c --!\n-->\n", "# Pays.\n#--\n# a --!> b --> c --!\n#++\n"
  end

  def test_a_section_is_hidden_with_any_number_of_hashes_as_rdoc_has_it
    assert_moves "Pays.\nThen.\n\n<!--\nAsk.\n:category: C#\n-->\n", "# Pays.\n##--\n# Ask.\n###++\n# Then.\n## :category: C#\n"
  end

  def test_says_that_hidden_text_is_in_the_source_of_the_page
    source = "the source of RDoc's pages has the text between #-- and #++ of %s, once it is in a signature file, and ri prints it"

    assert_equal [source], revealed("# Pays.\n#--\n# Ask.\n")
    assert_equal [source], revealed("# Pays.\n#--\n# Ask.\n", "markdown")
    assert_equal [""], revealed("# Pays.\n# :category: Money\n")
  end

  def test_says_that_hidden_text_shows_when_the_comment_cannot_be_converted
    assert_match(/\ARDoc's pages show the text/, revealed("# <<< a\n#--\n# Ask.\n", "rd").first)
  end

  def test_directives_go_where_a_page_would_not_show_them
    assert_moves "Pays.\n\n<!--\nAsk.\n:category: Money\n:yields:\n-->\n", "# Pays.\n#\n# :category: Money\n# :yields:\n#--\n# Ask.\n#++\n"
    assert_moves "Pays `it`.\n\n<!--\n:category: Money\n-->\n", "# Pays `it`.\n#\n# :category: Money\n", "markdown"
  end

  def test_a_call_sequence_comes_first_as_code
    assert_moves "    pay(sum) -> true\n      pay(sum, *b)\n\n    pay\n\nPays.\n", "# Pays.\n#\n# :call-seq:\n#   pay(sum) -> true\n#     pay(sum, *b)\n#\n#   pay\n"
    assert_moves "    pay(sum)\n\nPays.\n", "# call-seq: pay(sum)\n#\n# Pays.\n", "markdown"
  end

  def test_reading_a_comment_again_repeats_no_warning_of_rdocs
    comment = RDoc::Comment.new("Pays.", RDoc::TopLevel.new("lib/shop.rb"))
    comment.line = 1

    assert_silent { assert_equal "    pay\n\nPays.", Conveyance::Ruby::RdocMarkings.new(" call-seq:\n   pay\n Pays.", comment).around("Pays.").words }
  end

  def test_what_only_looks_like_a_mark_of_a_hidden_section_is_text
    assert_moves "Pays --\nMore.\n", "# Pays --\n# More.\n", "markdown"
    assert_moves "Pays.\n\n<!--\n++i\n-->\n", "# Pays.\n#--\n#++i\n"
  end

  def test_a_line_that_includes_a_file_is_text
    assert_moves "Pays.\n:include: ../../secret\n:include: a.txt\n", "# Pays.\n# :include: ../../secret\n# :include: a.txt\n"
    assert_moves "Pays.\n:include: ../../secret\n", "##\n# Pays.\n# :include: ../../secret\n", "markdown"
  end

  def test_what_only_looks_like_a_directive_stays_text
    assert_moves "Pays.\n:a:: b\n\\:c: d\n", "# Pays.\n# :a:: b\n# \\:c: d\n", "markdown"
  end

  def test_a_label_of_several_words_is_bold_so_that_the_list_stays_a_list
    markdown = "**dry run**\n:   Prints the moves.\n\nquiet\n:   Prints less.\n"

    assert_moves markdown, "# [dry run] Prints the moves.\n# [quiet] Prints less.\n"
    assert_moves markdown, "# dry run:: Prints the moves.\n# quiet:: Prints less.\n"
    assert_equal 2, page(markdown).scan("<dt>").size
  end

  def test_each_label_of_an_item_is_bold
    markdown = "**a b**\n**c d**\n:   e\n"

    assert_moves markdown, "# [a b]\n# [c d] e\n"
    assert_equal 2, page(markdown).scan("<strong>").size
  end

  def test_only_a_label_that_markdown_would_not_read_is_bold
    assert_moves "`a b`\n:   c\n\n*a b*\n:   c\n\n:a\n:   c\n", "# [<tt>a b</tt>] c\n# [<em>a b</em>] c\n# [:a] c\n"
    assert_moves "**a b `c`**\n:   d\n", "# [*a* b +c+] d\n"
  end

  def test_markup_that_markdown_lacks_does_not_stop_the_run
    assert_includes moved("# [a b] c\n#\n#       d\n"), "a b"
    ["((<b", "((-a-)) b", "<<< a"].each { |text| assert_moves "#{text}\n", "# #{text}\n", "rd" }
    assert_moves "Pays.\n\n  Examples\n", "# Pays.\n#\n#   Examples\n", "tomdoc"
  end

  def test_a_comment_line_of_rd_is_still_in_the_project
    assert_includes moved("# Pays.\n#\n# # Ask the bank.\n", "rd"), "Ask the bank."
  end

  def test_the_comment_lines_of_rd_are_in_the_page_unseen
    assert_moves "Pays C# now. More.\n\n<!--\nAsk the bank:\n#   #now\n-->\n\n<!--\nHide.\n:category: Money\n-->\n", "# Pays C# now.\n# # Ask the bank:\n# #\n# ##   #now\n# More.\n#--\n# Hide.\n#++\n# :category: Money\n", "rd"
    assert_equal "\n<p>Pays.</p>\n<!--\nAsk.\n-->", page(moved("# Pays.\n# # Ask.\n", "rd")).chomp
  end

  def test_only_a_line_that_rd_takes_for_a_comment_is_one
    assert_moves "\\# Pays.\n", "# # Pays.\n"
    assert_moves "Pays.\n\n    # till\n\n```\n# code\n```\n", "# Pays.\n#\n#   # till\n#\n# ```\n# # code\n# ```\n", "rd"
    assert_includes moved("# : a\n#   ```\n# # Ask.\n#   ```\n", "rd"), "<!--\nAsk.\n-->"
  end

  def test_does_not_hide_a_fault_in_another_markup
    fault = -> (_comment) { raise NoMethodError }

    Conveyance::Ruby::MarkedComment.stub(:of, fault) { assert_raises(NoMethodError) { moved("# Pays.\n") } }
  end

  def test_leaves_another_tools_directive
    assert_moves "Pays `it`.\n\n<!--\nAsk.\n-->\n", "# Pays +it+.\n# standard:disable A\n#--\n# Ask.\n# standard:disable B\n"
  end

  def test_directives_keep_the_order_that_the_comment_has_them_in
    assert_moves "Pays.\n\n<!--\n:category: Money\n:yields: sum\n:category: Cash\n-->\n", "# Pays.\n# :category: Money\n# :yields: sum\n# :category: Cash\n"
  end

  def test_a_directive_that_is_there_twice_keeps_the_text_of_both
    comment = "# :call-seq:\n#   pay(sum) -> receipt\n#\n# Pays.\n#\n# :call-seq:\n#   pay(sum, tip) -> receipt\n#\n# :category: Money\n# :category: Cash\n"

    assert_moves "    pay(sum) -> receipt\n\n    pay(sum, tip) -> receipt\n\nPays.\n\n<!--\n:category: Money\n:category: Cash\n-->\n", comment
  end
end
