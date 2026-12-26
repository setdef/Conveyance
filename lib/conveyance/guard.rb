# frozen_string_literal: true

module Conveyance
  class Guard
    def initialize(console, windows: Gem.win_platform?, signals: Signal, processes: Process)
      @console = console
      @windows = windows
      @signals = signals
      @processes = processes
    end

    def run
      # Ruby's own answer to a fault is a status of 1, which means here that a
      # comment would move.
      yield
    rescue SignalException => signal
      stop(signal)
    rescue StandardError, ScriptError, NoMemoryError, SystemStackError => fault
      report(fault)
    end

    def leave(status)
      # Ruby's own exit waits for every thread to end, and on Windows a thread
      # that reads half a line from a console ends only with the line. Nothing is
      # left to flush: each stream writes at once.
      @processes.exit!(status)
    end

    private def stop(signal)
      @console.say(signal.is_a?(Unfinished) ? "conveyance: stopping. Running the same command again finishes the move" : "conveyance: stopping")
      die(signal.signo)
    end

    # A shell stops its script only when the signal itself ends the program.
    # Windows has no such ending, so there the status says which signal it was.
    private def die(number)
      unless @windows
        @signals.trap(number, "SYSTEM_DEFAULT")
        @processes.kill(number, @processes.pid)
      end
      128 + number
    end

    private def report(fault)
      FaultReport.new(fault:).lines.each { |line| @console.say(line) }
      ExitStatus::PROBLEM
    end
  end
end
