# frozen_string_literal: true

require "tmpdir"

# Runs a command in a project's root, and presses Ctrl-C once it has printed
# something, while nothing has read the rest.
class CtrlC
  # Presses Ctrl-C as a POSIX terminal does, by signaling a process group.
  class ProcessGroup
    def initialize(processes: Process)
      @processes = processes
    end

    def spawn(*command, **) = @processes.spawn(*command, pgroup: true, **)

    # A terminal signals every process of the foreground group. A group whose
    # processes have all ended can't be signaled, and then the status tells.
    def press(group)
      @processes.kill("INT", -group)
    rescue Errno::ESRCH, Errno::EPERM
      nil
    end
  end

  # Presses Ctrl-C as Windows does, on a console, which sends it to every
  # program on that console. So this process leaves its console for one of its
  # own, and can't go back: tasks/press_ctrl_c.rb does this in a process whose
  # streams are pipes. +kernel+ calls the functions of Windows' kernel32.dll.
  class Console
    def initialize(kernel, processes: Process)
      @kernel = kernel
      @processes = processes
    end

    def spawn(*command, **)
      # Fails when there is no console to leave.
      @kernel.call("FreeConsole")
      call("AllocConsole")
      # A process in a new process group ignores Ctrl-C, and so does every
      # process that it starts. A CI runner can start its steps in one.
      call("SetConsoleCtrlHandler", nil, 0)
      pid = @processes.spawn(*command, **)
      # The press reaches this process too.
      call("SetConsoleCtrlHandler", nil, 1)
      pid
    end

    def press(_pid) = call("GenerateConsoleCtrlEvent", 0, 0)

    private def call(function, *)
      @kernel.call(function, *) || raise("#{function} failed")
    end
  end

  # +keyboard+ starts the command and presses Ctrl-C for it, and +options+ are
  # Process.spawn's.
  def initialize(command, keyboard: ProcessGroup.new, environment: {}, **options)
    @command = command
    @keyboard = keyboard
    @environment = environment
    @options = options
  end

  def call(root, *words)
    Dir.mktmpdir do |folder|
      errors = File.join(folder, "stderr")
      reader, writer = IO.pipe
      pid = @keyboard.spawn(@environment, *@command, *words, chdir: root, out: writer, err: errors, **@options)
      writer.close
      out = reader.read(1).to_s
      @keyboard.press(pid)
      out << reader.read
      reader.close
      status = Process.wait2(pid).last
      [out, File.read(errors), status.signaled? ? "SIG#{Signal.signame(status.termsig)}" : status.exitstatus]
    end
  end
end
