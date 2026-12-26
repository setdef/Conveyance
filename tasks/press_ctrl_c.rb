# frozen_string_literal: true

# ruby tasks/press_ctrl_c.rb COMMAND [WORD...]
#
# On Windows, runs the command in the current folder, presses Ctrl-C once it
# has printed something, then prints what it printed and exits as it did. The
# press takes a console that no other program is on (CtrlC::Console), so it
# has a process to itself.

require "fiddle"
require_relative "ctrl_c"

# The functions of Windows' kernel32.dll that CtrlC::Console calls.
class Kernel32
  ARGUMENTS = {
    "FreeConsole" => [],
    "AllocConsole" => [],
    "SetConsoleCtrlHandler" => [Fiddle::TYPE_VOIDP, Fiddle::TYPE_INT],
    "GenerateConsoleCtrlEvent" => [Fiddle::TYPE_INT, Fiddle::TYPE_INT],
  }.freeze

  # Whether the function succeeded: each of these returns zero when it fails.
  def call(name, *)
    address = Fiddle.dlopen("kernel32.dll")[name]
    Fiddle::Function.new(address, ARGUMENTS.fetch(name), Fiddle::TYPE_INT).call(*) != 0
  end
end

out, err, status = CtrlC.new(ARGV, keyboard: CtrlC::Console.new(Kernel32.new)).call(Dir.pwd)
$stdout.write(out)
$stderr.write(err)
exit status
