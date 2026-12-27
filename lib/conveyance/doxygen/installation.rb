# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Installation < InstalledProgram
      def self.on_path = named("doxygen")

      def work_in(workplace)
        program = path
        Release.of(program).confirm(program)
        # Doxygen 1.18.0 sometimes ends with a fault on a Mac, and does its work the next
        # time.
        return if (1..3).any? { workplace.work?(program) }

        raise Unready, "#{program} ended before it had read the project's files, three times. Try another version of Doxygen"
      end

      private def absence = "doxygen comments are read with Doxygen, and there is no #{name} on your PATH. Install it with your package manager, or from https://www.doxygen.nl/download.html"
    end
  end
end
