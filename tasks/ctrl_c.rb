# frozen_string_literal: true

require "tmpdir"

# Runs a command in a project's root, and presses Ctrl-C once it has printed
# something, while nothing has read the rest. It presses it as a POSIX terminal
# does, by signaling a process group.
class CtrlC
  # +options+ are Process.spawn's.
  def initialize(command, environment: {}, **options)
    @command = command
    @environment = environment
    @options = options
  end

  def call(root, *words)
    Dir.mktmpdir do |folder|
      errors = File.join(folder, "stderr")
      reader, writer = IO.pipe
      pid = Process.spawn(@environment, *@command, *words, chdir: root, out: writer, err: errors, pgroup: true, **@options)
      writer.close
      out = reader.read(1).to_s
      interrupt(pid)
      out << reader.read
      reader.close
      status = Process.wait2(pid).last
      [out, File.read(errors), status.signaled? ? "SIG#{Signal.signame(status.termsig)}" : status.exitstatus]
    end
  end

  # A terminal signals every process of the foreground group. A group whose
  # processes have all ended can't be signaled, and then the status tells.
  private def interrupt(group)
    Process.kill("INT", -group)
  rescue Errno::ESRCH, Errno::EPERM
    nil
  end
end
