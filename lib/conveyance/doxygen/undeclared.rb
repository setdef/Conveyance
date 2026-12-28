# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Undeclared < Data.define(:name, :code)
      def destination(written)
        return Nowhere.call(name, code.body? ? "void x(void)" : "int x") if code.call?(name)

        place = written.mention(name.word)
        place ? Nowhere.unlike(name, place) : Destination.new(name:, statements: [])
      end
    end
  end
end
