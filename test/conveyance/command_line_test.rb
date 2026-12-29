# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class CommandLineTest < Minitest::Test
  # The part of a session that these requests use.
  Session = Data.define(:console)

  SPEC = File.expand_path("../../conveyance.usage.kdl", __dir__)

  MOVE = %w[move rdoc --as=markdown].freeze

  def request(*words) = Conveyance::CommandLine.new(words).request

  # The status and both streams of a command line's answer.
  def answer(*words)
    out = StringIO.new
    err = StringIO.new
    status = request(*words).answer(Session.new(console: Conveyance::Console.new(out:, err:)))
    [status, out.string, err.string]
  end

  def run_of(action = "move", kinds: ["rdoc"], form: "markdown", folder: ".", paths: [], quiet: false)
    Conveyance::Run.new(action:, move: Conveyance::CommandText.new(kinds:, forms: { "rdoc" => form }.compact, folder:, paths:), quiet:)
  end

  def assert_mistake(message, help, *words)
    assert_equal [2, "", "conveyance: #{message}. Run conveyance #{help} to see more\n"], answer(*words), words.join(" ")
  end

  def test_reads_each_command_and_form
    assert_equal run_of, request(*MOVE)
    assert_equal run_of(form: "written"), request("move", "rdoc", "--as", "written")
    assert_equal run_of("check"), request("check", "--as=markdown", "rdoc")
    assert_equal run_of("dry-run"), request(*MOVE, "--dry-run")
    assert_equal run_of("dry-run"), request(*MOVE, "-n")
    assert_equal run_of(kinds: ["jsdoc"], form: nil), request("move", "jsdoc")
    assert_equal run_of("check", kinds: %w[rdoc jsdoc]), request("check", "rdoc", "jsdoc", "--as", "rdoc=markdown")
    assert_equal run_of("check", kinds: %w[jsdoc rdoc], form: nil), request("check", "jsdoc", "rdoc")
    assert_equal run_of("check", kinds: %w[jsdoc rdoc]), request("check", "jsdoc", "rdoc", "--as", "rdoc=markdown")
    assert_equal run_of, request("move", "rdoc", "--as=rdoc=markdown")
  end

  def test_leaves_what_the_words_do_not_say_to_the_settings
    assert_equal run_of(kinds: [], form: nil), request("move")
    assert_equal run_of("check", kinds: [], form: nil, quiet: true), request("check", "-q", "--no-input")
    assert_equal run_of("dry-run", form: nil), request("move", "rdoc", "-n")
  end

  def init_of(kinds: ["rdoc"], form: "markdown", folder: ".", quiet: false, asks: true)
    Conveyance::Init.new(command: Conveyance::CommandText.new(kinds:, forms: { "rdoc" => form }.compact, folder:, paths: []), quiet:, asks:)
  end

  def test_reads_the_files_and_folders_that_only_names
    assert_equal run_of(paths: ["lib/a.rb", "lib/shop"]), request(*MOVE, "--only", "lib/a.rb", "lib/shop")
    assert_equal run_of("check", paths: ["a", "b"], quiet: true), request("check", "--only", "a", "-q", "rdoc", "--as=markdown", "--only=b")
    assert_equal run_of(kinds: [], form: nil, paths: ["lib", "rdoc", "help"]), request("move", "--only", "lib", "rdoc", "help")
  end

  def test_only_needs_a_path
    ["", nil].each { |path| assert_mistake "--only needs a file or folder after it", "help move", *MOVE, "--only", *path }
    assert_mistake "--only needs a file or folder after it", "help check", "check", "--only", "-q"
    assert_mistake "--only needs a file or folder after it", "help check", "check", "--only", "lib", "--only"
  end

  def test_init_has_no_only
    assert_mistake "init has no --only flag", "help init", "init", "rdoc", "--as=markdown", "--only", "lib"
  end

  def test_the_help_of_move_and_check_has_only
    %w[move check].each { |command| assert_includes answer("help", command)[1], "--only <path>" }
    refute_includes answer("help", "init")[1], "--only"
  end

  def test_reads_what_init_is_to_write
    assert_equal init_of, request("init", "rdoc", "--as=markdown")
    assert_equal init_of(form: "written", folder: "gems/shop", quiet: true), request("-qC", "gems/shop", "init", "--as", "written", "rdoc")
    assert_equal init_of(kinds: [], form: nil), request("init")
    assert_equal init_of(kinds: [], form: nil, asks: false), request("init", "--no-input")
    assert_equal init_of(kinds: ["jsdoc"], form: nil), request("init", "jsdoc")
    assert_mistake "init has no --dry-run flag", "help init", "init", "rdoc", "--as=markdown", "--dry-run"
    assert_mistake "--as needs a kind of comment: conveyance init rdoc --as=written", "help init", "init", "--as=written"
  end

  def test_reads_the_flags_of_every_command_before_and_after_it
    expected = run_of(folder: "gems/shop", quiet: true)

    assert_equal expected, request(*MOVE, "--project", "gems/shop", "--quiet", "--no-input")
    assert_equal expected, request("-qC", "gems/shop", *MOVE)
    assert_equal expected, request("--no-input", "-qCgems/shop", *MOVE)
  end

  def test_the_last_value_counts
    assert_equal run_of(form: "written", folder: "b"), request("-C", "a", *MOVE, "-C", "b", "--as=written")
    assert_equal run_of(form: "written"), request(*MOVE, "--as=rdoc=written")
  end

  def test_a_kind_that_is_there_twice_counts_once
    assert_equal run_of, request(*MOVE, "rdoc")
  end

  def test_a_folder_can_have_an_equals_sign
    assert_equal run_of(folder: "a=b"), request("--project=a=b", *MOVE)
  end

  def test_an_attached_folder_that_starts_like_a_flag_is_a_folder
    %w[hooks queue Code Vendor].each do |folder|
      assert_equal run_of(folder:), request(*MOVE, "-C#{folder}")
      assert_equal run_of(folder:, quiet: true), request("-qC#{folder}", *MOVE)
    end
    assert_equal run_of(folder: "hooks"), request("-C=hooks", *MOVE)
  end

  def test_a_command_line_without_a_command_gets_a_short_help_and_says_why_it_fails
    introduction = <<~TEXT
      Conveyance moves each doc comment onto the signature it documents, and keeps it there.

        conveyance init   writes down what this project moves
        conveyance move   moves the comments
        conveyance check  lists those that would move, and exits with 1 if there are any

      Every command and flag: conveyance --help

      conveyance: no command was given, so no file changed
    TEXT

    [[], ["-q"], ["-C", "gems/shop"], ["-C", "help"]].each { |words| assert_equal [2, "", introduction], answer(*words), words.join(" ") }
  end

  def test_prints_the_version_and_the_ruby_it_runs_on
    assert_equal [0, "conveyance #{Conveyance::VERSION}\n#{RUBY_DESCRIPTION}\n", ""], answer("--version")
    assert_equal answer("--version"), answer("-qV", "-C", "gems/shop")
    assert_equal answer("--version"), answer("-V", "move")
  end

  def test_help_has_what_it_must
    status, page, error = answer("--help")

    assert_equal [0, ""], [status, error]
    ["conveyance check", "conveyance init\n", ".config/conveyance/config.kdl", "    move { rdoc as=markdown }\n", "-C, --project <dir>", "-V, --version", "    move { jsdoc }\n", "Kinds of comment:\n  rdoc ", "\n  jsdoc ", "\n  doxygen ", "    move { doxygen }\n", "Exit status:", "130, 143", "https://conveyance.setdef.com/", "https://forum.setdef.com/c/conveyance"].each { |part| assert_includes page, part }
    assert_includes page.tr("\n", " "), "When a comment can't move, Conveyance says which one, why, and what to do. No comment gets lost, and the code stays the same."
  end

  # tasks/check_app.rb compares each app that a release has with this file,
  # where it has no Ruby to run exe/conveyance with.
  def test_the_help_is_the_one_that_the_checks_of_the_apps_expect
    assert_equal File.read(File.expand_path("../../tasks/help.txt", __dir__)), answer("--help")[1]
  end

  def test_each_help_page_fits_in_80_columns
    [[], ["move"], ["check"], ["init"]].each { |command| assert_operator answer("help", *command)[1].lines(chomp: true).map(&:size).max, :<=, 80 }
  end

  def test_the_help_of_a_form_says_what_becomes_of_hidden_text
    %w[move check init].each do |command|
      page = answer("help", command)[1].squeeze(" \n").tr("\n", " ").squeeze(" ")

      assert_includes page, "RDoc hides what is between `#--` and `#++` in a Ruby file, and not in a signature file."
    end
  end

  def test_help_prints_whatever_else_is_on_the_command_line
    [%w[-h], %w[help], %w[--wat --help], %w[-qh], %w[-C -h], %w[--version --help], %w[foo -h], %w[--wat help], %w[help wat], %w[help -V], %w[help help], %w[-C move -h], %w[-q -C move -h], ["\xFF", "-h"]].each do |words|
      assert_equal answer("--help"), answer(*words), words.inspect
    end
  end

  def test_a_commands_help_prints_after_its_name
    page = answer("move", "--help")

    assert_match(/^Usage: conveyance move /, page[1])
    [%w[help move], %w[move -h], %w[-h move], %w[move rdoc --wat -h], %w[move ruby -qh], %w[--wat help move], %w[help move wat], %w[move -h check], %w[-C a move -h]].each do |words|
      assert_equal page, answer(*words), words.join(" ")
    end
    assert_match(/^Usage: conveyance check /, answer("help", "check")[1])
    assert_match(/^Usage: conveyance init /, answer("init", "-h")[1])
  end

  def test_names_an_unknown_command_and_lists_those_there_are
    grammar = Conveyance::Grammar.new(SPEC)

    assert_mistake "lib/a.rb isn't a command. The commands: move, check, init, help", "help", "lib/a.rb"
    assert_mistake "Invalid choice for arg kind: a, expected one of b isn't a command. The commands: move, check, init, help", "help", "Invalid choice for arg kind: a, expected one of b"
    assert_equal %w[move init check help], %w[move init check help jsdoc].select { |word| grammar.command?(word) }
  end

  def test_names_an_unknown_kind_and_lists_those_there_are
    assert_mistake "ruby isn't a kind of comment. The kinds: rdoc, jsdoc, doxygen", "help move", "move", "ruby", "--as=markdown"
    assert_mistake "lib/a.rb isn't a kind of comment. The kinds: rdoc, jsdoc, doxygen", "help check", "check", "rdoc", "lib/a.rb"
    assert_mistake "help isn't a kind of comment. The kinds: rdoc, jsdoc, doxygen", "help move", "move", "help"
  end

  def test_names_an_unknown_form_and_lists_those_there_are
    assert_mistake "html isn't a form. The forms: markdown, written, rdoc=markdown, rdoc=written", "help move", "move", "rdoc", "--as=html"
    assert_mistake "-q isn't a form. The forms: markdown, written, rdoc=markdown, rdoc=written", "help move", "move", "rdoc", "--as=-q"
  end

  def test_names_an_unknown_flag
    assert_mistake "conveyance has no --wat flag", "help", "--wat"
    assert_mistake "conveyance has no -qx flag", "help", "-qx"
    assert_mistake "move has no --wat flag", "help move", *MOVE, "--wat"
    assert_mistake "move has no --wat flag", "help move", "move", "jsdoc", "--wat"
    assert_mistake "move has no --qui flag", "help move", *MOVE, "--qui"
    assert_mistake "check has no -n flag", "help check", "check", "rdoc", "--as=written", "-n"
  end

  def test_names_a_flag_of_a_command_that_is_in_front_of_the_command
    assert_mistake "conveyance has no -n flag", "help move", "-n", *MOVE
    assert_mistake "conveyance has no --as=markdown flag", "help check", "-q", "--as=markdown", "check", "rdoc"
  end

  def test_names_an_empty_word
    assert_mistake "an empty word isn't a form. The forms: markdown, written, rdoc=markdown, rdoc=written", "help move", "move", "rdoc", "--as="
    assert_mistake "an empty word isn't a kind of comment. The kinds: rdoc, jsdoc, doxygen", "help move", "move", "", "--as=markdown"
    assert_mistake "an empty word isn't a command. The commands: move, check, init, help", "help", ""
  end

  def test_gives_the_command_that_does_what_check_did_in_0_1_0
    message = "--check is a command now: conveyance check rdoc --as=markdown"

    [%w[--check], %w[--check -q], %w[-C gems/shop --check], %w[--check=no]].each { |words| assert_mistake message, "help", *words }
    assert_mistake message, "help move", "move", "--check"
    assert_equal run_of("check"), request("check", "rdoc", "--as=markdown")
  end

  def test_a_form_needs_its_kind
    assert_mistake "--as needs a kind of comment: conveyance move rdoc --as=written", "help move", "move", "--as=written"
    assert_mistake "--as needs a kind of comment: conveyance check rdoc --as=markdown", "help check", "check", "--as", "markdown"
  end

  def test_a_form_has_its_kind_when_the_command_line_gives_several
    message = "with more than one kind, --as takes the kind too: --as rdoc="

    assert_mistake "#{message}markdown", "help move", "move", "rdoc", "jsdoc", "--as=markdown"
    assert_mistake "#{message}written", "help move", "move", "rdoc", "jsdoc", "--as=markdown", "--as=written"
    assert_mistake "--as needs a kind of comment: conveyance move rdoc --as=written", "help move", "move", "--as=markdown", "--as=written"
    assert_mistake "#{message}written", "help init", "init", "jsdoc", "rdoc", "--as", "rdoc=markdown", "--as", "written"
    assert_mistake "--as needs a kind of comment: conveyance move rdoc --as=markdown", "help move", "move", "--as=rdoc=markdown"
  end

  def test_a_kind_without_forms_takes_none
    assert_mistake "jsdoc comments always move as they are written, so leave out --as", "help move", "move", "jsdoc", "--as=rdoc=markdown"
    assert_mistake "jsdoc comments always move as they are written, so leave out --as", "help move", "move", "jsdoc", "--as=markdown"
    assert_mistake "jsdoc comments always move as they are written, so leave out --as", "help init", "init", "jsdoc", "--as=written"
    assert_mistake "doxygen comments always move as they are written, so leave out --as", "help move", "move", "doxygen", "--as=written"
    assert_mistake "jsdoc and doxygen comments always move as they are written, so leave out --as", "help move", "move", "jsdoc", "doxygen", "--as=written"
  end

  def test_refuses_a_flag_for_the_form_without_one
    assert_mistake "--as needs a form after it: markdown or written", "help move", "move", "rdoc", "--as"
    assert_mistake "--as needs a form after it: markdown or written", "help move", *MOVE, "--as"
  end

  def test_refuses_a_value_for_a_flag_that_takes_none
    assert_mistake "--dry-run takes no value, so leave out what follows the =", "help move", *MOVE, "--dry-run=no"
    assert_mistake "--quiet takes no value, so leave out what follows the =", "help", "--version", "--quiet=", "--no-input=a=b"
  end

  def test_refuses_a_folder_that_is_missing_or_empty
    assert_mistake "-C needs a folder after it", "help", "-C"
    assert_mistake "-C needs a folder after it", "help move", *MOVE, "--project"
    assert_mistake "-C needs a folder after it", "help move", *MOVE, "-C", ""
  end

  def test_refuses_a_word_that_is_not_utf_8
    assert_mistake "a word on the command line isn't valid UTF-8", "help move", *MOVE, "-C", "\xFF"
  end
end
