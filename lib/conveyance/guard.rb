# frozen_string_literal: true

module Conveyance
  class Guard
    def initialize(console, windows: Gem.win_platform?, signals: Signal, processes: Process)
      @console = console
      @windows = windows
      @signals = signals
      @processes = processes
    end

    # Ruby's own answers to a fault are a status of 1, which means here that a
    # comment would move.
    def run
      yield
    rescue SignalException => signal
      stop(signal)
    rescue StandardError, ScriptError, NoMemoryError, SystemStackError => fault
      report(fault)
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
      fault.backtrace.to_a.each { |line| @console.say(line) }
      @console.say("conveyance: a fault in Conveyance: #{fault.class}: #{fault.message}")
      VersionReport.new.lines.each { |line| @console.say(line) }
      @console.say("conveyance: report it at https://forum.setdef.com/c/conveyance")
      ExitStatus::PROBLEM
    end
  end
end
