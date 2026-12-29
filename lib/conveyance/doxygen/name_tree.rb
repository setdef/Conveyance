# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NameTree < SourceTree
      def read_into(_texts)
        super
      rescue FileError
        # What can't be listed, or leads out of the project, stops a run only where it isn't left
        # out, and that isn't known yet.
      end

      private def pass_over_into(_texts)
        # Its names are of no use, since no run changes it whatever the Doxyfile says.
      end

      private def take_into(texts)
        texts[file] = ""
      end
    end
  end
end
