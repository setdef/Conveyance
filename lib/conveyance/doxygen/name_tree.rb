# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NameTree < SourceTree
      private def pass_over_into(_texts)
        # Its names are of no use, since no run changes it whatever the Doxyfile says.
      end

      private def take_into(texts)
        texts[file] = ""
      end
    end
  end
end
