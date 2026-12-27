# frozen_string_literal: true

require_relative "../test_helper"
require "fileutils"
require "rbconfig"
require_relative "../../tasks/app_check"

class AppCheckTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MOVED = AppCheck::PROJECT.transform_values(&:last)
  STOPPED = ["", "conveyance: stopping\n", "SIGINT"].freeze

  # Stands for an app, and answers as Conveyance does, except where a test
  # says otherwise.
  class App
    def initialize(version: nil, check: nil, move: nil, writes: MOVED, check_writes: {}, settings: AppCheck::SETTINGS)
      @settings = settings
      @version = version || ["conveyance 1.2.3\nruby 9\n", "", 0]
      @check = check
      @move = move || [AppCheck::MOVES, "conveyance: moved 2 doc comments\n", 0]
      @writes = writes
      @check_writes = check_writes
    end

    def call(root, word, *words)
      return @version if word == "--version"
      return ["usage\n", "", 0] if word == "--help"
      return refused(words.last) if AppCheck::WORDS.include?(words.last)
      if word == "init"
        @asked = words.any?
        return initialized(root)
      end

      check = word == "check"
      write(root, check ? @check_writes : @writes)
      check ? checked : @move
    end

    private def refused(path) = ["", "conveyance: --only can't find #{path}: No such file or directory\n", 2]

    private def initialized(root)
      return ["", AppCheck::UNANSWERED, 2] unless @asked

      @settings.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(root, path)))
        File.binwrite(File.join(root, path), text)
      end
      ["", AppCheck::WROTE, 0]
    end

    private def checked
      @check || [AppCheck::MOVES, AppCheck::WOULD_MOVE, 1]
    end

    private def write(root, files) = files.each { |path, text| File.binwrite(File.join(root, path), text) }
  end

  def check(app: App.new, stop: -> (*) { STOPPED }, interrupted: "SIGINT", version: "1.2.3", ruby: "ruby 9", help: "usage\n", words: AppCheck::WORDS)
    AppCheck.new(app:, stop:, interrupted:, version:, ruby:, help:, words:).call
  end

  def assert_fails(start, **)
    failure = assert_raises(AppCheck::Failure) { check(**) }

    assert_operator failure.message, :start_with?, start
  end

  def test_fails_an_app_that_cannot_check_one_file
    app = App.new
    def app.call(root, word, *words) = words.include?("--only") ? ["", "conveyance: check has no --only flag\n", 2] : super

    assert_fails("a check of one file", app:)
  end

  def test_fails_an_app_that_prints_another_help
    assert_fails("--help:", help: "other\n")
  end

  # An app behind a command that drops what comes after an ampersand.
  class Cutting < App
    def call(root, word, *words) = super(root, word, *words.map { |part| part[/\A[^&]*/] })
  end

  def test_fails_an_app_that_gets_a_word_otherwise_than_it_was_typed
    assert_fails("the word a&b:", app: Cutting.new, words: ["a&b"])
  end

  def test_passes_an_app_that_answers_as_conveyance_does
    assert_silent { check }
  end

  def test_passes_exe_conveyance_and_gives_it_more_to_print_than_a_pipe_holds
    skip "Ruby 4.1.0 now and then ends the program with SIGABRT: [BUG] cannot create a new page after GC. Run this test again on a Ruby without that fault."

    app = AppCheck::Run.new([RbConfig.ruby, "-I#{File.join(ROOT, 'lib')}", File.join(ROOT, "exe", "conveyance")])
    printed = nil
    stop = lambda do |root, *words|
      printed = app.call(root, *words)
      STOPPED
    end

    help = File.read(File.join(ROOT, "tasks", "help.txt"))
    check(app:, stop:, version: Conveyance::VERSION, ruby: RUBY_DESCRIPTION, help:)

    out, *ending = printed

    assert_equal ["conveyance: 1000 doc comments would move\n", 1], ending
    assert_operator out.bytesize, :>, 2 * 65_536
  end

  def test_passes_an_app_that_exits_at_ctrl_c_where_that_is_how_it_ends
    assert_silent { check(stop: -> (*) { ["", "conveyance: stopping\n", 130] }, interrupted: 130) }
  end

  def test_fails_an_app_of_another_version
    assert_fails("--version:", version: "1.2.4")
  end

  def test_fails_an_app_on_another_ruby
    assert_fails("--version:", ruby: "ruby 10")
  end

  def test_fails_a_check_that_passes
    assert_fails("a check:", app: App.new(check: [AppCheck::MOVES, "", 0]))
  end

  def test_fails_a_check_that_writes
    assert_fails("a check: lib/shop/invoice.rb:", app: App.new(check_writes: MOVED))
  end

  def test_fails_an_app_that_prints_no_move
    assert_fails("a move:", app: App.new(move: ["", "conveyance: moved 2 doc comments\n", 0]))
  end

  def test_fails_an_app_that_leaves_the_comments_where_they_were
    assert_fails("a move: lib/shop/invoice.rb:", app: App.new(writes: {}))
  end

  # An app that does what the command line says and doesn't read the settings.
  class Unsettled < App
    def call(root, word, *words) = (words.empty? && %w[check move].include?(word)) ? ["", "conveyance: this project hasn't said what to move\n", 2] : super
  end

  def test_fails_an_app_that_does_not_read_the_settings
    assert_fails("a check:", app: Unsettled.new)
  end

  def test_fails_an_init_that_writes_something_else
    assert_fails("init:", app: App.new(settings: AppCheck::SETTINGS.transform_values { "move\n" }))
  end

  # An app that writes a file when nothing answers its questions.
  class Guessing < App
    def call(root, word, *words) = (word == "init" && words.empty?) ? super(root, word, "rdoc") : super
  end

  def test_fails_an_init_that_guesses_what_to_write
    assert_fails("init without an answer:", app: Guessing.new)
  end

  def test_fails_an_app_that_drops_the_comments
    assert_fails("a move: sig/shop/invoice.rbs:", app: App.new(writes: MOVED.slice("lib/shop/invoice.rb")))
  end

  def test_fails_an_app_that_runs_on_through_ctrl_c
    assert_fails("Ctrl-C:", stop: -> (*) { ["", "", 1] })
  end

  def test_fails_an_app_that_exits_instead_of_ending_by_the_signal
    assert_fails("Ctrl-C:", stop: -> (*) { ["", "conveyance: stopping\n", 130] })
  end

  def test_fails_an_app_that_stops_without_saying_so
    assert_fails("Ctrl-C:", stop: -> (*) { ["", "", "SIGINT"] })
  end

  # An app that answers as Conveyance does, and also leaves a file in the
  # project at one command line.
  class Littering < App
    def initialize(command_line, file: "draft")
      super()
      @command_line = command_line
      @file = file
    end

    def call(root, *words)
      answer = super
      File.binwrite(File.join(root, @file), "") if words == @command_line
      answer
    end
  end

  CHECK = ["check", *AppCheck::COMMENTS].freeze

  def test_fails_an_app_that_leaves_a_file_of_its_own_at_any_command
    {
      ["--version"] => "--version",
      ["--help"] => "--help",
      [*CHECK, "--only", "two words"] => "the word two words",
      ["init"] => "init without an answer",
      ["init", *AppCheck::COMMENTS] => "init",
      CHECK => "a check",
      [*CHECK, "--only", "sig/shop/invoice.rbs"] => "a check of one file",
      ["move", *AppCheck::COMMENTS] => "a move",
    }.each do |command_line, what|
      assert_fails("#{what}: the project's files:", app: Littering.new(command_line))
    end
  end

  def test_fails_an_app_that_leaves_a_hidden_file
    assert_fails("a check: the project's files:", app: Littering.new(CHECK, file: "lib/shop/.draft"))
  end

  def test_fails_an_app_that_leaves_a_file_at_ctrl_c
    stop = lambda do |root, *|
      File.binwrite(File.join(root, "lib", "ledger.rb.draft"), "")
      STOPPED
    end

    assert_fails("Ctrl-C: the project's files:", stop:)
  end
end
