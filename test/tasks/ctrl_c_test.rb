# frozen_string_literal: true

require_relative "../test_helper"
require "rbconfig"
require_relative "../../tasks/ctrl_c"

class CtrlCTest < Minitest::Test
  # Stands for Process, and remembers what was asked of it.
  class Processes
    attr_reader :asked

    def initialize(asked = [], refusal: nil)
      @asked = asked
      @refusal = refusal
    end

    def spawn(*command, **options)
      @asked << [:spawn, command, options]
      42
    end

    def kill(signal, pid)
      raise @refusal if @refusal

      @asked << [:kill, signal, pid]
    end
  end

  # Stands for Windows' kernel32.dll: each call succeeds, except those of
  # +failing+.
  class Kernel
    def initialize(asked, failing: [])
      @asked = asked
      @failing = failing
    end

    def call(name, *arguments)
      @asked << [name, *arguments]
      !@failing.include?(name)
    end
  end

  # Starts the program as it is, and remembers that Ctrl-C was pressed.
  class Keyboard
    attr_reader :pressed

    def spawn(*command, **) = Process.spawn(*command, **)

    def press(pid) = @pressed = pid
  end

  def test_presses_after_the_first_byte_and_returns_what_the_program_printed_and_how_it_ended
    keyboard = Keyboard.new
    program = [RbConfig.ruby, "--disable-gems", "-e", "print 'a' * 100_000; warn ARGV.first; exit 3"]

    out, err, ending = CtrlC.new(program, keyboard:).call(Dir.pwd, "stopping")

    assert_equal ["a" * 100_000, "stopping\n", 3], [out, err, ending]
    assert_kind_of Integer, keyboard.pressed
  end

  def test_a_posix_terminal_signals_the_group_of_a_program_it_starts_in_one
    processes = Processes.new
    keyboard = CtrlC::ProcessGroup.new(processes:)

    keyboard.press(keyboard.spawn("conveyance", chdir: "shop"))

    assert_equal [[:spawn, ["conveyance"], { pgroup: true, chdir: "shop" }], [:kill, "INT", -42]], processes.asked
  end

  def test_a_group_that_has_ended_cant_be_signaled_and_the_status_tells
    [Errno::ESRCH, Errno::EPERM].each do |refusal|
      assert_nil CtrlC::ProcessGroup.new(processes: Processes.new(refusal:)).press(42)
    end
  end

  # Ctrl-C reaches every program on a console, so the program gets a console
  # that only this process shares, and this process stops listening only once
  # the program has started, which would otherwise not listen either.
  def test_windows_presses_on_a_console_that_only_the_program_shares
    asked = []
    keyboard = CtrlC::Console.new(Kernel.new(asked, failing: ["FreeConsole"]), processes: Processes.new(asked))

    keyboard.press(keyboard.spawn("conveyance", chdir: "shop"))

    assert_equal [
      ["FreeConsole"],
      ["AllocConsole"],
      ["SetConsoleCtrlHandler", nil, 0],
      [:spawn, ["conveyance"], { chdir: "shop" }],
      ["SetConsoleCtrlHandler", nil, 1],
      ["GenerateConsoleCtrlEvent", 0, 0],
    ], asked
  end

  def test_windows_says_which_call_failed
    %w[AllocConsole SetConsoleCtrlHandler GenerateConsoleCtrlEvent].each do |function|
      keyboard = CtrlC::Console.new(Kernel.new([], failing: [function]), processes: Processes.new)

      error = assert_raises(RuntimeError) { keyboard.press(keyboard.spawn("conveyance")) }

      assert_equal "#{function} failed", error.message
    end
  end
end
