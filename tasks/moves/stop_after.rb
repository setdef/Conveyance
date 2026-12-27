# frozen_string_literal: true

# Loaded into a run of Conveyance by Moves::Conveyance#stop_after. It ends the run
# without a chance to tidy up, as the system does after `kill -9`, once the run has
# renamed as many files as MOVES_STOP_AFTER says. Conveyance puts each file in place
# that way.
module StopAfter
  @left = Integer(ENV.fetch("MOVES_STOP_AFTER"))

  def self.count
    @left -= 1
    # The status that a shell gives a program after that signal.
    exit!(137) if @left.zero?
  end

  def rename(...) = super.tap { StopAfter.count }
end

File.singleton_class.prepend(StopAfter)
