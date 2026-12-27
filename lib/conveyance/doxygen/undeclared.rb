# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Undeclared
      def initialize(files, definition)
        @files = files
        @definition = definition
      end

      def obstacle(name) = @definition.call?(name.to_s) ? Obstacle.call(name) : Obstacle.unlike(@files.mention(name.word))
    end
  end
end
