# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../new_texts"
require "conveyance/ruby/tools"

class RubyTest < Minitest::Test
  include NewTexts

  def plan(lib, sig, **others)
    files = { "lib/shop.rb" => lib, "sig/shop.rbs" => sig, **others.transform_keys(&:to_s) }
    Conveyance::Plan.new(Conveyance::Ruby::Kind.new.language("markdown", nil), Conveyance::Sources.new(files), left: NOTHING_LEFT)
  end

  def assert_moves(expected_lib, expected_sig, lib, sig, **others)
    plan = plan(lib, sig, **others)

    assert_empty plan.problems.map(&:to_s)
    assert_equal [expected_lib, expected_sig], new_texts(plan).values_at("lib/shop.rb", "sig/shop.rbs")
    assert_empty plan(expected_lib, expected_sig, **others).moves
  end

  # Moves the comment on `code`, alone in a class, onto `signature`.
  def assert_moves_member(code, signature)
    assert_moves(
      "class Till\n#{code.gsub(/^(?=.)/, '  ')}end\n",
      "class Till\n  # Takes `it`.\n  #{signature}\nend\n",
      "class Till\n  # Takes +it+.\n#{code.gsub(/^(?=.)/, '  ')}end\n",
      "class Till\n  #{signature}\nend\n"
    )
  end

  def assert_problems(expected, lib, sig, **others) = assert_equal(expected, plan(lib, sig, **others).problems.map(&:to_s))

  def test_moves_each_comment_as_markdown
    lib = <<~RUBY
      # Sells things.
      module Shop
        # The most it holds.
        LIMIT = 5

        ##
        # Takes the money:
        #
        #   till.pay
        class Till
          # Counts +it+.
          def count
            # The drawer is open.
            1
          end
        end
      end
    RUBY
    sig = <<~RBS
      module Shop
        LIMIT: Integer

        class Till
          def count: () -> Integer
        end
      end
    RBS

    assert_moves(<<~RUBY, <<~RBS, lib, sig)
      module Shop
        LIMIT = 5

        class Till
          def count
            # The drawer is open.
            1
          end
        end
      end
    RUBY
      # Sells things.
      module Shop
        # The most it holds.
        LIMIT: Integer

        # Takes the money:
        #
        #     till.pay
        class Till
          # Counts `it`.
          def count: () -> Integer
        end
      end
    RBS
  end

  def test_moves_code_fences_and_tables_as_they_were_written
    text = "# Pays:\n# ```ruby\n# till.pay # => 5\n# ```\n#\n# | Coin | Sum |\n# |------|----:|\n# | Cent | 1 |\n"

    [nil, "rdoc", "tomdoc", "markdown"].each do |markup|
      assert_moves "class Till\nend\n", "#{text}class Till\nend\n", "#{text}class Till\nend\n", "class Till\nend\n", ".rdoc_options": markup ? "markup: #{markup}\n" : ""
    end
  end

  def test_moves_a_methods_comment
    assert_moves_member "def pay = 1\n", "def pay: () -> Integer"
    assert_moves_member "def self.pay = 1\n", "def self.pay: () -> Integer"
    assert_moves_member "def initialize = nil\n", "def initialize: () -> void"
    assert_moves_member "def initialize = nil\n", "def self.new: () -> instance"
    assert_moves_member "protected def pay = 1\n", "def pay: () -> Integer"
    assert_moves_member "alias pay take\ndef take = 1\n", "alias pay take\n  def take: () -> Integer"
    assert_moves_member "def pay=(sum)\nend\n", "attr_writer pay: Integer"
    assert_moves_member "def pay = 1\n", "attr_accessor pay: Integer"
    assert_moves_member "def self.pay = 1\n", "attr_reader self.pay: Integer"
    assert_moves_member "alias_method :pay, :take\ndef take = 1\n", "def pay: () -> Integer\n  def take: () -> Integer"
  end

  def test_moves_a_singleton_alias
    lib = "class Till\n  class << self\n    def pay = 1\n    # Takes it.\n    alias take pay\n  end\nend\n"

    assert_moves(lib.sub("    # Takes it.\n", ""), "class Till\n  def self.pay: () -> Integer\n  # Takes it.\n  alias self.take self.pay\nend\n", lib, "class Till\n  def self.pay: () -> Integer\n  alias self.take self.pay\nend\n")
  end

  def test_moves_an_attributes_comment
    assert_moves_member "attr_reader :sum\n", "attr_reader sum: Integer"
    assert_moves_member "attr_writer :sum\n", "attr_writer sum: Integer"
    assert_moves_member "attr_accessor :sum\n", "def sum: () -> Integer"
  end

  def test_moves_a_module_functions_comment
    lib = "module Till\n  module_function\n\n  # Takes it.\n  def pay = 1\nend\n"

    assert_moves(lib.sub("  # Takes it.\n", ""), "module Till\n  # Takes it.\n  def self?.pay: () -> Integer\nend\n", lib, "module Till\n  def self?.pay: () -> Integer\nend\n")
  end

  def test_moves_a_comment_on_two_attributes_onto_both
    lib = "class Till\n  # A sum.\n  attr_reader :cash, :card\nend\n"

    assert_moves(lib.sub("  # A sum.\n", ""), "class Till\n  # A sum.\n  attr_reader cash: Integer\n  # A sum.\n  attr_reader card: Integer\nend\n", lib, "class Till\n  attr_reader cash: Integer\n  attr_reader card: Integer\nend\n")
  end

  def test_moves_the_comment_of_a_constant_that_a_signature_declares_as_a_class
    assert_moves("Coin = Data.define(:size)\n", "# Money.\nclass Coin < Data\nend\n", "# Money.\nCoin = Data.define(:size)\n", "class Coin < Data\nend\n")
    assert_moves("module Shop\n  Coin = Data.define(:size)\nend\n", "module Shop\n  # Money.\n  class Coin < Data\n  end\nend\n", "module Shop\n  # Money.\n  Coin = Data.define(:size)\nend\n", "module Shop\n  class Coin < Data\n  end\nend\n")
  end

  def test_moves_a_comment_onto_a_name_written_with_its_namespace
    lib = "module Shop\n  # Pays.\n  class Till\n  end\nend\n# Lends.\nclass Bank\nend\n"
    sig = "class Shop::Till\nend\nmodule Shop\n  class ::Bank\n  end\nend\n"

    assert_moves(lib.gsub(/^ *#.*\n/, ""), "# Pays.\nclass Shop::Till\nend\nmodule Shop\n  # Lends.\n  class ::Bank\n  end\nend\n", lib, sig)
  end

  def test_moves_a_comment_in_a_namespace_that_nothing_opens
    assert_moves("class Shop::Till\nend\n", "# Pays.\nclass Shop::Till\nend\n", "# Pays.\nclass Shop::Till\nend\n", "class Shop::Till\nend\n")
  end

  def test_a_class_with_an_alias_keeps_its_comments_under_its_first_name
    lib = "# Pays.\nclass Till\n  # Takes it.\n  def pay = 1\nend\n# Old name.\nRegister = Till\n"
    sig = "class Till\n  def pay: () -> Integer\nend\nRegister: singleton(Till)\n"

    assert_moves("class Till\n  def pay = 1\nend\nRegister = Till\n", "# Pays.\nclass Till\n  # Takes it.\n  def pay: () -> Integer\nend\n# Old name.\nRegister: singleton(Till)\n", lib, sig)
  end

  def test_a_comment_rdoc_hides_from_readers_stays
    # A constant and the class declared for it are separate objects to RDoc,
    # so moving the comment would publish it.
    # The directive is in two parts since Alibi, which bans it in this file's
    # comments, can't tell a string from one.
    directive = format(":%s:", "nodoc")
    { "LIMIT: Integer" => "LIMIT = 5", "class Item\n  end" => "Item = Data.define(:rid)" }.each do |declaration, code|
      plan = plan("module Shop\n  # Secret.\n  #{code} # #{directive}\nend\n", "module Shop\n  #{declaration}\nend\n")

      assert_empty plan.problems.map(&:to_s)
      assert_empty plan.moves
    end
  end

  def test_renders_files_in_the_order_rdoc_reads_them
    # Dir.glob lists a folder before the file named like it, and RDoc sorts.
    sources = Conveyance::Sources.new({ "lib/shop/till.rb" => "# Another.\nRATE = 5\n", "lib/shop.rb" => "# The first.\nRATE = 5\n" })

    # RDoc prints only the first comment on a constant.
    assert_equal "The first.", Conveyance::Ruby::Kind.new.language("markdown", nil).render(sources).fetch("RATE").text
  end

  def test_puts_the_comment_above_the_declarations_annotations
    assert_moves("def pay = 1\n", "class Object\n  # Takes it.\n  %a{pure}\n  %a{memoized}\n  def pay: () -> Integer\nend\n", "# Takes it.\ndef pay = 1\n", "class Object\n  %a{pure}\n  %a{memoized}\n  def pay: () -> Integer\nend\n")
  end

  def test_a_comment_that_starts_with_code_keeps_its_indentation
    assert_moves("LIMIT = 5\n", "#     a\n#\n# c\nLIMIT: Integer\n", "#   a\n#\n# c\nLIMIT = 5\n", "LIMIT: Integer\n")
  end

  def test_reads_the_comments_of_a_project_that_writes_markdown_as_they_are
    assert_moves("LIMIT = 5\n", "# - The `most`\nLIMIT: Integer\n", "# - The `most`\nLIMIT = 5\n", "LIMIT: Integer\n", ".rdoc_options": "---\nmarkup: markdown\n")
    assert_moves("LIMIT = 5\n", "# `Most`\nLIMIT: Integer\n", "# +Most+\nLIMIT = 5\n", "LIMIT: Integer\n", ".rdoc_options": "---\nold_markup: markdown\n")
    assert_moves("# :markup: markdown\n\nLIMIT = 5\n", "# The `most` *ever*.\nLIMIT: Integer\n", "# :markup: markdown\n\n# The `most` *ever*.\nLIMIT = 5\n", "LIMIT: Integer\n")
  end

  def test_reads_the_markup_named_below_the_comments_that_ruby_reads
    [
      "# frozen_string_literal: true\n\n",
      "#!/usr/bin/env ruby\n# encoding: utf-8\n# frozen_string_literal: true\n\n",
      "\uFEFF# frozen_string_literal: true\n\n",
      "# -*- frozen_string_literal: true -*-\n\n",
      "# -*- mode: ruby -*-\n# frozen_string_literal: true\n\n",
      "# frozen_string_literal: true\n",
    ].each do |top|
      lib = "#{top}# :markup: markdown\n\n# The [`most`](https://example.com) *ever*.\nLIMIT = 5\n"

      assert_moves(lib.sub(/^# The.*\n/, ""), "# The [`most`](https://example.com) *ever*.\nLIMIT: Integer\n", lib, "LIMIT: Integer\n")
    end
  end

  def test_leaves_what_rdoc_does_not_publish
    lib = <<~RUBY
      # frozen_string_literal: true

      # standard:disable Style/Documentation
      class Till
        # Rounds twice.
        private def round = 1

      =begin
      :nodoc:
      =end
        def count = 1

        # Counts coins.
        include Comparable

        # Not documented.
        define_method(:sort) { 1 }
      end
    RUBY

    assert_empty plan(lib, "class Till\n  def count: () -> Integer\n  private def round: () -> Integer\nend\n").moves
  end

  def test_a_comment_with_a_tools_directive_leaves_only_that
    assert_moves("#--\n# standard:disable A\ndef pay = 1\n", "class Object\n  # Takes it.\n  def pay: () -> Integer\nend\n", "# Takes it.\n# standard:disable A\ndef pay = 1\n", "class Object\n  def pay: () -> Integer\nend\n")
  end

  def test_leaves_the_comments_that_ruby_reads_where_ruby_reads_them
    ["# encoding: us-ascii\n", "#!/usr/bin/env ruby\n# encoding: us-ascii\n", "# frozen_string_literal: true\n"].each do |top|
      assert_moves("#{top}class Till\nend\n", "# Pays.\nclass Till\nend\n", "#{top}# Pays.\nclass Till\nend\n", "class Till\nend\n")
    end
    assert_moves("#--\n# typed: true\n# frozen-string-literal: true\nclass Till\nend\n", "# Pays.\nclass Till\nend\n", "# typed: true\n# frozen-string-literal: true\n# Pays.\nclass Till\nend\n", "class Till\nend\n")
  end

  def test_names_the_comment_that_may_be_for_a_tool
    assert_problems ["lib/shop.rb:1: LIMIT has a line that looks like a directive for a tool, brakeman:ignore. Put it below a line that is only #--, or if it is documentation, move this comment onto its declaration by hand."], "# Most.\n# brakeman:ignore\nLIMIT = 5\n", "LIMIT: Integer\n"
  end

  def test_names_the_comment_that_ruby_takes_a_setting_from
    objection = "Till has a line in its comment that Ruby takes a setting for the file from, such as its encoding. Put that line in another comment above this one, with a blank line between them, or if it is documentation, write the setting in a comment of its own at the top of the file."

    assert_problems ["lib/shop.rb:1: #{objection}"], "# Reads in encoding: us-ascii first.\nclass Till\nend\n", "class Till\nend\n"
    assert_problems ["lib/shop.rb:2: #{objection}"], "#!/usr/bin/env ruby\n## coding: us-ascii\nclass Till\nend\n", "class Till\nend\n"
    assert_problems ["lib/shop.rb:1: #{objection}"], "# Adds:\n#\n#   frozen_string_literal: true\nclass Till\n  NAME = \"a\"\nend\n", "class Till\nend\n"
  end

  def test_a_setting_at_the_top_lets_a_comment_that_ruby_would_take_it_from_move
    ["# encoding: us-ascii\n", "#!/usr/bin/env ruby\n# encoding: us-ascii\n"].each do |top|
      assert_moves("#{top}\nclass Till\nend\n", "# Reads in encoding: us-ascii first.\nclass Till\nend\n", "#{top}\n# Reads in encoding: us-ascii first.\nclass Till\nend\n", "class Till\nend\n")
    end
  end

  def test_names_the_comment_it_cannot_place
    assert_problems ["lib/shop.rb:2: Till#pay has no declaration. Declare it in sig/shop.rbs."], "class Till\n  # Takes it.\n  def pay = 1\nend\n", "class Till\nend\n"
  end

  # RDoc drops such a line from the top of a file, and here the comment goes there.
  def test_names_the_comment_that_would_be_an_editors_line_at_the_top_of_the_signature
    lib = "x = 1\n# :markup: markdown\n# Emacs finds -*- mode: ruby -*- there.\nLIMIT = 5\n"

    assert_problems ["lib/shop.rb:2: LIMIT would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there."], lib, "LIMIT: Integer\n"
    assert_empty plan(lib, "\nLIMIT: Integer\n").problems
  end

  def test_leaves_alone_a_file_that_rdoc_reads_as_another_language
    assert_empty plan("# :markup: rd\n\n# Most.\nLIMIT = 5\n", "LIMIT: Integer\n").moves
  end

  def test_moves_text_that_only_starts_like_a_directive
    [
      "encoding: the one to read it in",
      "encoding: UTF-8",
      "coding: is fun",
      "frozen_string_literal: true",
      "typed: whether to cast",
      "standard: the one the bank has",
      "steep: a hill",
      "rubocop: a police robot",
    ].each do |text|
      assert_moves("x = 1\nLIMIT = 5\n", "# Most.\n#\n# #{text}\nLIMIT: Integer\n", "x = 1\n# Most.\n#\n# #{text}\nLIMIT = 5\n", "LIMIT: Integer\n")
    end
  end

  def test_moves_code_that_looks_like_a_directive
    assert_moves("LIMIT = 5\n", "# Reads:\n#\n#     CSV.foreach(\"a.csv\",\n#       encoding: \"UTF-8\",\n#       headers: true)\nLIMIT: Integer\n", "# Reads:\n#\n#   CSV.foreach(\"a.csv\",\n#     encoding: \"UTF-8\",\n#     headers: true)\nLIMIT = 5\n", "LIMIT: Integer\n")
  end

  def test_an_interface_is_not_a_place_for_a_comment
    assert_problems ["lib/shop.rb:1: Object#pay has no declaration. Declare it in sig/shop.rbs."], "# Takes it.\ndef pay = 1\n", "interface _Till\n  def pay: () -> Integer\nend\n"
  end

  # RDoc prints the comments in Ruby files before those in signature files, so one that
  # has moved comes after one that hasn't.
  def test_finishes_an_interrupted_move_of_two_comments_on_one_class
    bare = "class Till\nend\n"
    files = { "lib/a.rb": bare, "sig/a.rbs": "# Pays.\n#{bare}", "lib/z.rb": "# Counts.\n#{bare}", "sig/z.rbs": "# Counts.\n#{bare}" }

    assert_equal({ "lib/z.rb" => bare }, new_texts(plan("", "", **files)))
    assert_equal({ "lib/z.rb" => bare, "sig/z.rbs" => "# Counts.\n#{bare}" }, new_texts(plan("", "", **files, "sig/z.rbs": bare)))
  end

  def test_finishes_an_interrupted_move
    lib = "# Takes +it+.\ndef pay = 1\n"
    sig = "class Object\n  # Takes `it`.\n  def pay: () -> Integer\nend\n"

    assert_equal({ "lib/shop.rb" => "def pay = 1\n" }, new_texts(plan(lib, sig)))
  end

  def test_looks_first_in_the_signature_file_of_the_same_name
    lib = "# Sells.\nmodule Shop\nend\n"
    plan = plan(lib, "module Shop\nend\n", "sig/a.rbs": "module Shop\nend\n")

    assert_equal ["lib/shop.rb:1: Shop -> sig/shop.rbs:1"], plan.moves.map(&:to_s)
  end

  def test_moves_the_comments_of_a_class_that_two_files_open_onto_the_signature_of_each
    changes = new_texts(plan("# Pays `it`.\nclass Till\nend\n", "class Till\nend\n", "lib/z.rb": "# Counts `it`.\nclass Till\nend\n", "sig/z.rbs": "class Till\nend\n"))

    assert_equal ["# Pays `it`.\nclass Till\nend\n", "# Counts `it`.\nclass Till\nend\n"], changes.values_at("sig/shop.rbs", "sig/z.rbs")
  end

  def test_a_moved_comment_keeps_its_lines
    comment = "# Takes +it+.\n#\n# - in coins,\n#   or notes\n# - by card\n#\n# @param sum [Integer] the sum\n# @return [Boolean] whether it worked\n"

    assert_moves("def pay = 1\n", "class Object\n#{comment.sub('+it+', '`it`').gsub(/^/, '  ')}  def pay: () -> Integer\nend\n", "#{comment}def pay = 1\n", "class Object\n  def pay: () -> Integer\nend\n")
  end

  def test_moves_a_comment_in_tomdoc
    lib = "class Till\n  # Public: Takes it.\n  #\n  # sum - The Integer,\n  #       in cents.\n  def pay(sum) = 1\nend\n"

    assert_moves("class Till\n  def pay(sum) = 1\nend\n", "class Till\n  # Takes it.\n  #\n  # sum\n  # :   The Integer,\n  #     in cents.\n  def pay: (Integer) -> Integer\nend\n", lib, "class Till\n  def pay: (Integer) -> Integer\nend\n", ".rdoc_options": "markup: tomdoc\n")
  end

  def test_names_a_tomdoc_comment_that_stands_for_a_method
    lib = "class Till\n  # Public: Takes it.\n  #\n  # Signature\n  #\n  #   pay_<kind>(sum)\n\n  # Internal: Most.\n  LIMIT = 5\nend\n"

    assert_problems ["lib/shop.rb:2: Till#pay_<kind> has no declaration. Declare it in sig/shop.rbs."], lib, "class Till\n  LIMIT: Integer\nend\n", ".rdoc_options": "markup: tomdoc\n"
  end

  def test_moves_what_the_projects_settings_publish
    lib = "class Till\n  # Takes it.\n  private def pay = 1\nend\n"
    sig = "class Till\n  private def pay: () -> Integer\nend\n"

    assert_empty plan(lib, sig).moves
    assert_equal 1, plan(lib, sig, ".rdoc_options": "--- !ruby/object:RDoc::Options\nvisibility: :private\nmarkup: rdoc\ntab_width: 8\nrdoc_include: []\nstatic_path: []\n").moves.size
  end

  def test_moves_the_comment_of_a_class_that_has_a_nodoc_line_in_it
    lib = "# Pays.\nclass Till\n  # Takes it.\n  def pay = 1\n\n=begin\n:nodoc:\n=end\n  LIMIT = 5\n\n  # Counts it.\n  def count = 1\nend\n"
    sig = "class Till\n  def pay: () -> Integer\n  LIMIT: Integer\n  def count: () -> Integer\nend\n"

    assert_moves(lib.sub("# Pays.\n", "").sub("  # Takes it.\n", ""), "# Pays.\n#{sig.sub('  def pay', "  # Takes it.\n  def pay")}", lib, sig)
  end

  def test_names_two_comments_on_one_name
    sig = "class Till\n  def self.new: () -> instance\n  def initialize: () -> void\n  def pay: () -> Integer\nend\n"
    {
      "# Pays.\nclass Till\nend\n\n# Pays.\nclass Till\nend\n" => "lib/shop.rb:5: Till has another comment at lib/shop.rb:1",
      "class Till\n  # Opens it.\n  def self.new = super\n\n  # Counts it.\n  def initialize = nil\nend\n" => "lib/shop.rb:5: Till.new has another comment at lib/shop.rb:2",
      "class Till\n  if CASH\n    # Takes it.\n    def pay = 1\n  else\n    # Takes it.\n    def pay = 2\n  end\nend\n" => "lib/shop.rb:6: Till#pay has another comment at lib/shop.rb:3",
    }.each { |lib, problem| assert_problems ["#{problem}. Keep one of the two."], lib, sig }
    assert_problems ["lib/z.rb:1: Till has another comment at lib/shop.rb:1. Keep one of the two."], "# Pays.\nclass Till\nend\n", sig, "lib/z.rb": "# Pays.\nclass Till\nend\n"
  end

  def test_leaves_alone_a_file_that_rdoc_leaves_out
    lib = "# Pays.\nclass Till\nend\n"
    sig = "class Till\nend\n"

    [{ ".rdoc_options": "exclude:\n- lib/shop\n" }, { "lib/.document": "bank.rb\n" }, { ".document": "sig" }].each do |settings|
      assert_equal [[], []], [plan(lib, sig, **settings).moves, plan(lib, sig, **settings).problems], settings
    end
  end

  def test_names_a_comment_whose_signature_file_rdoc_leaves_out
    lib = "# Pays.\nclass Till\nend\n"
    objection = "lib/shop.rb:1: Till would go to sig/shop.rbs, which RDoc leaves out of the documentation. Change that in .rdoc_options or a .document file."

    assert_problems [objection], lib, "class Till\nend\n", ".document": "lib"
    assert_problems [objection], lib, "class Till\n", "sig/bank.rbs": "class Bank\nend\n", ".rdoc_options": "exclude: [sig/shop]"
  end

  def test_names_only_the_names_of_a_comment_that_rdoc_leaves_no_place_for
    lib = "class Till\n  # A sum.\n  attr_reader :cash, :card\nend\n"
    lost = plan(lib, "class Till\nend\n", "sig/a.rbs": "class Till\n  attr_reader cash: Integer\nend\n", ".rdoc_options": "exclude: [sig/shop]")

    assert_equal ["lib/shop.rb:2: Till#card would go to sig/shop.rbs, which RDoc leaves out of the documentation. Change that in .rdoc_options or a .document file."], lost.problems.map(&:to_s)
    assert_equal ["lib/shop.rb:2"], lost.places.map(&:to_s)
  end

  def test_reads_a_comment_on_several_names_once_and_has_each_name_in_a_problem
    lib = "module Till\n  module_function\n\n  # A sum.\n  # brakeman:ignore\n  def pay = 1\n\n  def count = 1\nend\n"
    reading = Conveyance::Ruby::Kind.new.language("markdown", nil).read(Conveyance::Sources.new("lib/till.rb" => lib, "sig/till.rbs" => "", ".rdoc_options" => "visibility: :private\n"))

    assert_equal [["Till#pay", "Till.pay"]], reading.comments.map(&:names)
    assert_equal ["Till#pay", "Till.pay"], reading.problems.map { |problem| problem.to_s[/Till\S+/] }
  end

  def test_moves_a_comment_past_a_signature_file_that_rdoc_leaves_out
    plan = plan("# Pays.\nclass Till\nend\n", "class Till\nend\n", "sig/a.rbs": "class Till\nend\n", ".rdoc_options": "exclude: [sig/shop]")

    assert_equal ["lib/shop.rb:1: Till -> sig/a.rbs:1"], plan.moves.map(&:to_s)
    assert_equal ["sig/a.rbs", "lib/shop.rb"], new_texts(plan).keys
  end

  def test_names_settings_it_cannot_read
    ["markup: [", "--- !ruby/object:Object {}\n", "markdown", "exclude: lib", "exclude: ['(']"].each do |settings|
      error = assert_raises(Conveyance::FileError) { plan("", "", ".rdoc_options": settings) }

      assert_match(/\A\.rdoc_options: not settings that RDoc can read: .+\. Fix that\.\z/, error.message)
    end
  end

  def test_names_every_signature_file_that_rbs_cannot_parse
    error = assert_raises(Conveyance::FileError) { plan("", "class Till\n  def x: (\nend\n", "sig/z.rbs": "end\n") }

    assert_equal ["sig/shop.rbs:3", "sig/z.rbs:1"], error.problems.map { |problem| problem.spot.to_s }
  end

  def test_names_every_file_that_ruby_or_rbs_cannot_parse
    error = assert_raises(Conveyance::FileError) { plan("# Pays.\nclass Till\n", "end\n", "lib/z.rb": "x = 1\ndef pay = )\ndef take = )\n") }

    assert_equal ["lib/shop.rb:2", "lib/z.rb:2", "sig/shop.rbs:1"], error.problems.map { |problem| problem.spot.to_s }
    assert_match(%r{\Alib/shop\.rb:2: not valid Ruby \(.+\)\. Correct it, or have RDoc leave it out in \.rdoc_options or a \.document file\.$}, error.message)
  end

  def test_leaves_alone_a_file_that_ruby_cannot_parse_and_rdoc_leaves_out
    assert_empty plan("class <%= name %>\nend\n", "class Till\nend\n", ".rdoc_options": "exclude: [lib/shop]").problems
  end

  def test_does_not_name_a_comment_that_may_be_declared_in_a_file_that_rbs_cannot_parse
    assert_raises(Conveyance::FileError) { plan("# Pays.\nclass Till\nend\n", "class Till\n") }
  end

  def test_moves_comments_in_each_form_of_the_command_line
    spec = Ferro::UsageLib::Spec.parse_file(File.expand_path("../../conveyance.usage.kdl", __dir__))
    forms = %w[move check].map { |command| spec.cmd.subcommands.fetch(command).flags.find { |flag| flag.name == "as" }.arg.choices.choices }

    assert_equal [%w[markdown written rdoc=markdown rdoc=written]] * 2, forms
    assert_equal [Conveyance::Ruby::AsMarkdown, Conveyance::Ruby::AsWritten], forms.first.first(2).map { |form| Conveyance::Ruby::Kind.new.language(form, nil).manner.class }
  end

  def test_a_startdoc_in_a_comment_still_counts_for_the_code_below_it
    lib = "class Till\n  # #{format(':%s:', 'stopdoc')}\n\n  def a = 1\n\n  # Pays.\n  # :startdoc:\n  def pay = 1\n\n  def count = 1\nend\n"
    sig = "class Till\n  def pay: () -> Integer\n  def count: () -> Integer\nend\n"
    left = new_texts(plan(lib, sig)).fetch("lib/shop.rb")

    assert_equal ["Till#count"], plan(left.sub("  def count", "  # Counts.\n  def count"), sig).moves.flat_map { |move| move.comment.names }
  end

  def test_a_startdoc_in_a_comment_stops_no_run_for_code_without_a_declaration
    lib = "class Till\n  # #{format(':%s:', 'stopdoc')}\n\n  def a = 1\n\n  # Pays.\n  # :startdoc:\n  def pay = 1\n\n  def count = 1\nend\n"

    assert_empty plan(lib, "class Till\n  def pay: () -> Integer\nend\n").problems.map(&:to_s)
  end

  def test_the_markup_that_a_files_first_comment_names_still_counts_below_it
    left = new_texts(plan("# :markup: markdown\n# Pays `it`.\nclass Till\n  def pay = 1\nend\n", "class Till\n  def pay: () -> Integer\nend\n")).fetch("lib/shop.rb")

    assert_moves(left, "class Till\n  # Counts *it*.\n  def pay: () -> Integer\nend\n", left.sub("  def pay", "  # Counts *it*.\n  def pay"), "class Till\n  def pay: () -> Integer\nend\n")
  end

  def test_a_directive_that_shows_or_hides_the_code_around_it_stays
    hidden = format(":%s:", "nodoc")
    lib = "module Shop\n  # Sells.\n  # #{hidden}\n  class Till\n  end\n\n  # Secret.\n  def pay = 1\nend\n"

    assert_moves(lib.sub("  # Sells.\n", ""), "module Shop\n  # Sells.\n  class Till\n  end\nend\n", lib, "module Shop\n  class Till\n  end\nend\n")

    lib = "class Till # #{hidden}\n  # Pays.\n  # :doc:\n  def pay = 1\n\n  # Counts.\n  def count = 1\nend\n"

    assert_moves(lib.gsub(/^  # (?:Pays|Counts)\.\n/, ""), "class Till\n  # Pays.\n  def pay: () -> Integer\n  # Counts.\n  def count: () -> Integer\nend\n", lib, "class Till\n  def pay: () -> Integer\n  def count: () -> Integer\nend\n")
  end

  def test_names_the_same_comment_on_what_two_places_define
    lib = "module Shop\n  # In percent.\n  RATE = 5\nend\n"
    sig = "module Shop\n  RATE: Integer\nend\n"

    assert_equal ["lib/shop.rb:2: Shop::RATE has another comment at lib/a.rb:2. Keep one of the two."], plan(lib, sig, "lib/a.rb": lib, "sig/a.rbs": sig).problems.map(&:to_s)
    assert_problems ["lib/shop.rb:5: Till#pay has another comment at lib/shop.rb:2. Keep one of the two."], "class Till\n  # The pay.\n  attr_reader :pay\n\n  # The pay.\n  def pay = @pay\nend\n", "class Till\n  def pay: () -> Integer\nend\n"
  end

  def test_finds_its_files_in_lib_and_sig
    assert_equal "Move the comments that RDoc documents, from lib/ to sig/?", Conveyance::Ruby::Kind.new.question
    assert_equal ["lib/ and sig/", ["lib/**/*.rb", "sig/**/*.rbs", ".rdoc_options", ".document", "lib/**/.document", "sig/**/.document"]], [Conveyance::Ruby::Kind.new.layout.to_s, Conveyance::Ruby::Kind.new.layout.patterns]
  end
end
