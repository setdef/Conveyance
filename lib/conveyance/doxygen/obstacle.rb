# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Obstacle < Data.define(:message, :counted)
      def self.in_source(name, parameter:, macro:)
        return new(message: ["has a comment on one of its parameters. Write it in the comment of the function, with \\param"], counted: false) if parameter

        new(message: ["is a macro, and Doxygen takes it for the name of a function. Say in the project's Doxyfile what it stands for, such as MACRO_EXPANSION = YES and PREDEFINED = \"#{name.word}(x)=x\""], counted: false) if macro
      end

      def self.unlike(place)
        return unless place

        new(message: ["is declared at ", place, ", and Doxygen doesn't take that for the same thing. Give its parameters the same types in both, say in PREDEFINED in the project's Doxyfile what a macro in front of it stands for, or take the declaration out of a @cond"], counted: true)
      end

      def self.shared = new(message: ["is a namespace that several headers open. Move its comment by hand to the one that it belongs in, or start it with /* to keep it here"], counted: true)
    end
  end
end
