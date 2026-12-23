# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class CommandLineTest < Minitest::Test
  # The part of a session that these requests use.
  Session = Data.define(:console)

  def request(*words) = Conveyance::CommandLine.new(words).request

  # The status and both streams of a command line's answer.
  def answer(*words)
    out = StringIO.new
    err = StringIO.new
    status = request(*words).answer(Session.new(console: Conveyance::Console.new(out:, err:)))
    [status, out.string, err.string]
  end

  def run_of(folder: ".", check: false, quiet: false) = Conveyance::Run.new(folder:, check:, quiet:)

  def mistake(message) = [2, "", "conveyance: #{message}. Run conveyance --help to see how to use it.\n"]

  def test_no_words_ask_for_a_run_on_the_current_folder
    assert_equal run_of, request
  end

  def test_reads_each_flag_of_a_run
    assert_equal run_of(folder: "gems/shop", check: true, quiet: true), request("--check", "--project", "gems/shop", "--quiet")
    assert_equal run_of(folder: "gems/shop", quiet: true), request("-qCgems/shop")
  end

  def test_the_last_folder_counts
    assert_equal run_of(folder: "b"), request("-C", "a", "-C", "b")
  end

  def test_a_folder_can_have_an_equals_sign
    assert_equal run_of(folder: "a=b"), request("--project=a=b")
  end

  def test_prints_the_version_and_the_ruby_it_runs_on
    assert_equal [0, "conveyance #{Conveyance::VERSION}\n#{RUBY_DESCRIPTION}\n", ""], answer("--version")
    assert_equal answer("--version"), answer("--check", "-qV", "-C", "")
  end

  def test_help_has_what_it_must_and_fits_in_80_columns
    status, page, error = answer("--help")

    assert_equal [0, ""], [status, error]
    ["conveyance --check", "-C, --project <dir>", "-V, --version", "Exit status:", "130, 143", "https://setdef.github.io/Conveyance/", "https://forum.setdef.com/c/conveyance"].each { |part| assert_includes page, part }
    assert_operator page.lines(chomp: true).map(&:size).max, :<=, 80
  end

  def test_help_explains_at_length
    assert_includes answer("--help")[1].tr("\n", " "), "When Conveyance can't place every comment, it changes no file"
  end

  def test_says_whether_a_word_asks_for_help
    grammar = Conveyance::Grammar.new(File.expand_path("../../conveyance.usage.kdl", __dir__))

    assert_same true, grammar.asks_for_help?("-qh")
    assert_same false, grammar.asks_for_help?("--wat")
    assert_same false, grammar.asks_for_help?("-q")
  end

  def test_help_prints_whatever_else_is_on_the_command_line
    [%w[-h], %w[--wat --help], %w[-qh], %w[-C -h], %w[--version --help], %w[foo -h]].each do |words|
      assert_equal answer("--help"), answer(*words), words.join(" ")
    end
  end

  def test_an_attached_folder_that_starts_like_a_flag_is_a_folder
    %w[hooks queue Code Vendor].each do |folder|
      assert_equal run_of(folder:), request("-C#{folder}")
      assert_equal run_of(folder:, quiet: true), request("-qC#{folder}")
    end
    assert_equal run_of(folder: "hooks"), request("-C=hooks")
  end

  def test_names_an_unknown_flag
    assert_equal mistake("unknown flag: --wat"), answer("--wat")
    assert_equal mistake("unknown flag: -qx"), answer("-qx")
  end

  def test_suggests_check_for_a_dry_run
    %w[-n --dry-run].each do |word|
      assert_equal mistake("there is no #{word} flag. To see what would move, run conveyance --check"), answer(word)
    end
  end

  def test_says_that_it_works_on_a_whole_project
    assert_equal mistake("lib/a.rb isn't a flag. Conveyance works on a whole project; choose which with -C"), answer("lib/a.rb")
  end

  def test_refuses_a_value_for_a_flag_that_takes_none
    assert_equal mistake("--check takes no value, so leave out what follows the ="), answer("--check=no")
    assert_equal mistake("--quiet takes no value, so leave out what follows the ="), answer("--version", "--quiet=")
  end

  def test_refuses_a_folder_that_is_missing_or_empty
    assert_equal mistake("-C needs a folder after it"), answer("-C")
    assert_equal mistake("-C needs a folder after it"), answer("--project", "-q")
    assert_equal mistake("-C was given an empty folder name"), answer("-C", "")
  end

  def test_refuses_a_word_that_is_not_utf_8
    assert_equal mistake("a word on the command line isn't valid UTF-8"), answer("-C", "\xFF")
  end
end
