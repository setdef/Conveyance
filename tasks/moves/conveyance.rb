# frozen_string_literal: true

require "rbconfig"
require "timeout"
require "tmpdir"
require_relative "answer"

module Moves
  # The command that a person types, from this repository, with a time limit, since
  # no run may go on without end.
  class Conveyance
    PROGRAM = File.expand_path("../../exe/conveyance", __dir__)

    STOP = File.expand_path("stop_after.rb", __dir__)

    def initialize(program: PROGRAM, seconds: 300)
      @program = program
      @seconds = seconds
    end

    # Runs it in +folder+ with +words+.
    def call(folder, *words) = run(folder, [@program, *words])

    # The same, but the run ends at once, as after `kill -9`, when it has put +files+
    # files in place.
    def stop_after(files, folder, *words) = run(folder, ["-r", STOP, @program, *words], "MOVES_STOP_AFTER" => files.to_s)

    private def run(folder, words, environment = {})
      Dir.mktmpdir do |streams|
        out, err = %w[out err].map { |name| File.join(streams, name) }
        pid = Process.spawn(environment, RbConfig.ruby, *words, chdir: folder, in: File::NULL, out:, err:)
        status = wait(pid)
        Answer.new(out: read(out), err: read(err), status: status&.exitstatus)
      end
    end

    private def wait(pid)
      Timeout.timeout(@seconds) { Process.wait2(pid).last }
    rescue Timeout::Error
      Process.kill("KILL", pid)
      Process.wait(pid)
      nil
    end

    private def read(file) = File.read(file, encoding: Encoding::UTF_8).scrub
  end
end
